-- Cartwise initial schema. Conventions:
--   * ids are ULIDs (client-generated for synced rows)
--   * timestamps are INTEGER epoch milliseconds (UTC)
--   * money is INTEGER minor units + ISO-4217 currency/exponent
--   * every synced row carries seq (per-house), clocks (HLC map) and deleted_at
PRAGMA foreign_keys = ON;

-- ───────── accounts ─────────
CREATE TABLE users (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL UNIQUE COLLATE NOCASE,
  email_verified_at INTEGER,
  password_hash TEXT NOT NULL,            -- scrypt$N$r$p$<salt_b64>$<hash_b64>
  display_name TEXT NOT NULL,
  color TEXT NOT NULL,
  locale TEXT NOT NULL DEFAULT 'en',
  created_at INTEGER NOT NULL,
  deleted_at INTEGER
);

CREATE TABLE sessions (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token_hash TEXT NOT NULL UNIQUE,
  device_label TEXT,
  platform TEXT,
  created_at INTEGER NOT NULL,
  last_used_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL
);
CREATE INDEX idx_sessions_user ON sessions(user_id);

CREATE TABLE auth_tokens (
  token_hash TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  kind TEXT NOT NULL CHECK (kind IN ('verify_email','reset_password')),
  expires_at INTEGER NOT NULL,
  used_at INTEGER
);

-- ───────── geo ─────────
CREATE TABLE countries (
  iso2 TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  currency TEXT NOT NULL,
  currency_exp INTEGER NOT NULL,
  languages TEXT NOT NULL,
  timezone TEXT NOT NULL,
  flag TEXT NOT NULL,
  price_tier TEXT NOT NULL DEFAULT 'B' CHECK (price_tier IN ('A','B'))
);

CREATE TABLE cities (
  geoname_id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  ascii_name TEXT NOT NULL,
  country_iso2 TEXT NOT NULL REFERENCES countries(iso2),
  admin1 TEXT,
  lat REAL,
  lon REAL,
  timezone TEXT,
  population INTEGER
);
CREATE INDEX idx_cities_country_pop ON cities(country_iso2, population DESC);
CREATE VIRTUAL TABLE cities_fts USING fts5(
  name, ascii_name,
  country_iso2 UNINDEXED, geoname_id UNINDEXED,
  tokenize='unicode61 remove_diacritics 2'
);

-- ───────── houses ─────────
CREATE TABLE houses (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  owner_id TEXT NOT NULL REFERENCES users(id),
  country_code TEXT NOT NULL REFERENCES countries(iso2),
  city_geoname_id INTEGER NOT NULL,
  city_name TEXT NOT NULL,
  currency TEXT NOT NULL,
  currency_exp INTEGER NOT NULL,
  language TEXT NOT NULL,
  timezone TEXT NOT NULL,
  profile_json TEXT NOT NULL DEFAULT '{"adults":2,"children":0,"babies":0,"pets":0}',
  diet_json TEXT NOT NULL DEFAULT '[]',
  settings_json TEXT NOT NULL DEFAULT '{"photos":true,"prices":true,"altHints":true,"aiAutocomplete":true,"tripBudgetMinor":null}',
  ai_budget_usd_micros INTEGER NOT NULL DEFAULT 3000000,
  ai_state TEXT NOT NULL DEFAULT 'no_key' CHECK (ai_state IN ('no_key','ok','key_error','paused_budget')),
  seq INTEGER NOT NULL DEFAULT 0,
  clocks TEXT NOT NULL DEFAULT '{}',
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  last_active_at INTEGER NOT NULL DEFAULT 0,
  deleted_at INTEGER
);
CREATE INDEX idx_houses_owner ON houses(owner_id);
CREATE INDEX idx_houses_active ON houses(last_active_at) WHERE deleted_at IS NULL;

CREATE TABLE house_members (
  house_id TEXT NOT NULL REFERENCES houses(id) ON DELETE CASCADE,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role TEXT NOT NULL CHECK (role IN ('owner','member')),
  joined_at INTEGER NOT NULL,
  seq INTEGER NOT NULL,
  clocks TEXT NOT NULL DEFAULT '{}',
  removed_at INTEGER,
  PRIMARY KEY (house_id, user_id)
);
CREATE INDEX idx_members_user ON house_members(user_id);

CREATE TABLE house_invites (
  code_hash TEXT PRIMARY KEY,
  house_id TEXT NOT NULL REFERENCES houses(id) ON DELETE CASCADE,
  created_by TEXT NOT NULL REFERENCES users(id),
  expires_at INTEGER NOT NULL,
  max_uses INTEGER NOT NULL DEFAULT 10,
  uses INTEGER NOT NULL DEFAULT 0,
  revoked_at INTEGER,
  created_at INTEGER NOT NULL
);
CREATE INDEX idx_invites_house ON house_invites(house_id);

CREATE TABLE house_secrets (
  house_id TEXT PRIMARY KEY REFERENCES houses(id) ON DELETE CASCADE,
  key_ciphertext BLOB NOT NULL,           -- iv(12) || AES-256-GCM(ciphertext||tag)
  key_version INTEGER NOT NULL DEFAULT 1,
  key_last4 TEXT NOT NULL,
  key_label TEXT,
  status TEXT NOT NULL DEFAULT 'valid' CHECK (status IN ('valid','invalid','out_of_credit')),
  limit_remaining_usd_micros INTEGER,
  validated_at INTEGER NOT NULL
);

CREATE TABLE audit_events (
  id TEXT PRIMARY KEY,
  house_id TEXT,
  actor_user_id TEXT,
  kind TEXT NOT NULL,
  payload_json TEXT NOT NULL DEFAULT '{}',
  created_at INTEGER NOT NULL
);
CREATE INDEX idx_audit_house ON audit_events(house_id, created_at);

-- ───────── AI accounting ─────────
CREATE TABLE ai_usage (
  id TEXT PRIMARY KEY,
  house_id TEXT NOT NULL,
  user_id TEXT,
  feature TEXT NOT NULL,
  model TEXT NOT NULL,
  provider TEXT,
  input_tokens INTEGER,
  output_tokens INTEGER,
  cost_usd_micros INTEGER NOT NULL,
  latency_ms INTEGER,
  ok INTEGER NOT NULL,
  cache_hit INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL
);
CREATE INDEX idx_usage_house_time ON ai_usage(house_id, created_at);
CREATE INDEX idx_usage_house_feature_time ON ai_usage(house_id, feature, created_at);

CREATE TABLE house_spend (
  house_id TEXT NOT NULL,
  ym TEXT NOT NULL,
  usd_micros INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (house_id, ym)
);

CREATE TABLE ai_config (
  key TEXT PRIMARY KEY,
  value_json TEXT NOT NULL,
  updated_at INTEGER NOT NULL
);

-- ───────── list data (synced) ─────────
CREATE TABLE lists (
  id TEXT PRIMARY KEY,
  house_id TEXT NOT NULL REFERENCES houses(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  emoji TEXT NOT NULL DEFAULT '🛒',
  sort INTEGER NOT NULL DEFAULT 0,
  clocks TEXT NOT NULL DEFAULT '{}',
  seq INTEGER NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER
);
CREATE INDEX idx_lists_house_seq ON lists(house_id, seq);

CREATE TABLE stores (
  id TEXT PRIMARY KEY,
  house_id TEXT NOT NULL REFERENCES houses(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  section_order TEXT NOT NULL,
  trips_learned INTEGER NOT NULL DEFAULT 0,
  last_used_at INTEGER,
  clocks TEXT NOT NULL DEFAULT '{}',
  seq INTEGER NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER
);
CREATE INDEX idx_stores_house_seq ON stores(house_id, seq);

CREATE TABLE items (
  id TEXT PRIMARY KEY,
  house_id TEXT NOT NULL REFERENCES houses(id) ON DELETE CASCADE,
  list_id TEXT NOT NULL REFERENCES lists(id),
  raw_text TEXT NOT NULL,
  name TEXT NOT NULL,
  name_source TEXT NOT NULL DEFAULT 'raw' CHECK (name_source IN ('raw','ai','user')),
  name_en TEXT,
  canonical_key TEXT,
  quantity REAL,
  unit TEXT,
  note TEXT,
  aisle_id TEXT NOT NULL DEFAULT 'other',
  aisle_source TEXT NOT NULL DEFAULT 'local' CHECK (aisle_source IN ('local','jev','llm','crowd','user')),
  aisle_conf REAL,
  importance REAL,
  importance_level TEXT CHECK (importance_level IN ('nice','should','must')),
  importance_source TEXT CHECK (importance_source IN ('jev','llm','user','rule')),
  price_typ_minor INTEGER,
  price_low_minor INTEGER,
  price_high_minor INTEGER,
  price_basis_value REAL,
  price_basis_unit TEXT,
  price_piece_g REAL,
  price_source TEXT CHECK (price_source IN ('ai','history','user')),
  price_conf REAL,
  alt_json TEXT,
  dup_of TEXT,
  photo_key TEXT,
  photo_source TEXT CHECK (photo_source IN ('catalog','user')),
  status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open','checked','not_found')),
  checked_by TEXT,
  checked_at INTEGER,
  price_paid_minor INTEGER,
  trip_id TEXT,
  enrich_state TEXT NOT NULL DEFAULT 'none' CHECK (enrich_state IN ('none','pending','done','blocked','paused_budget','failed')),
  enrich_attempts INTEGER NOT NULL DEFAULT 0,
  needs_clarification INTEGER NOT NULL DEFAULT 0,
  diet_conflict INTEGER NOT NULL DEFAULT 0,
  created_by TEXT NOT NULL,
  clocks TEXT NOT NULL DEFAULT '{}',
  seq INTEGER NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER
);
CREATE INDEX idx_items_house_seq ON items(house_id, seq);
CREATE INDEX idx_items_house_open ON items(house_id, list_id, status) WHERE deleted_at IS NULL;
CREATE INDEX idx_items_enrich ON items(enrich_state, updated_at) WHERE enrich_state IN ('pending','blocked','paused_budget');
CREATE INDEX idx_items_canonical ON items(house_id, canonical_key) WHERE deleted_at IS NULL;
CREATE INDEX idx_items_trip ON items(house_id, trip_id) WHERE trip_id IS NOT NULL;

CREATE TABLE trips (
  id TEXT PRIMARY KEY,
  house_id TEXT NOT NULL REFERENCES houses(id) ON DELETE CASCADE,
  store_id TEXT REFERENCES stores(id),
  list_id TEXT REFERENCES lists(id),
  status TEXT NOT NULL CHECK (status IN ('active','finished','cancelled')),
  started_by TEXT NOT NULL REFERENCES users(id),
  started_at INTEGER NOT NULL,
  ended_at INTEGER,
  budget_minor INTEGER,
  est_total_minor INTEGER,
  actual_total_minor INTEGER,
  items_bought INTEGER,
  items_missing INTEGER,
  claims TEXT NOT NULL DEFAULT '{}',
  check_order TEXT NOT NULL DEFAULT '[]',
  clocks TEXT NOT NULL DEFAULT '{}',
  seq INTEGER NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER
);
CREATE INDEX idx_trips_house_seq ON trips(house_id, seq);
CREATE INDEX idx_trips_active ON trips(house_id, status) WHERE status = 'active' AND deleted_at IS NULL;

CREATE TABLE purchase_history (
  id TEXT PRIMARY KEY,
  house_id TEXT NOT NULL REFERENCES houses(id) ON DELETE CASCADE,
  canonical_key TEXT NOT NULL,
  name TEXT NOT NULL,
  aisle_id TEXT NOT NULL,
  quantity REAL,
  unit TEXT,
  price_paid_minor INTEGER,
  price_basis_value REAL,
  price_basis_unit TEXT,
  currency TEXT NOT NULL,
  currency_exp INTEGER NOT NULL,
  bought_at INTEGER NOT NULL,
  trip_id TEXT,
  seq INTEGER NOT NULL
);
CREATE INDEX idx_hist_house_key ON purchase_history(house_id, canonical_key, bought_at);
CREATE INDEX idx_hist_house_seq ON purchase_history(house_id, seq);
CREATE INDEX idx_hist_house_trip ON purchase_history(house_id, trip_id);

CREATE TABLE house_item_prefs (
  house_id TEXT NOT NULL REFERENCES houses(id) ON DELETE CASCADE,
  canonical_key TEXT NOT NULL,
  preferred_brand TEXT,
  alt_dismissed_at INTEGER,
  restock_snoozed_until INTEGER,
  clocks TEXT NOT NULL DEFAULT '{}',
  seq INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (house_id, canonical_key)
);
CREATE INDEX idx_prefs_house_seq ON house_item_prefs(house_id, seq);

-- ───────── global caches ─────────
CREATE TABLE catalog_items (
  canonical_key TEXT PRIMARY KEY,
  name_en TEXT NOT NULL,
  aisle_id TEXT NOT NULL,
  aisle_conf REAL,
  aisle_source TEXT NOT NULL DEFAULT 'jev',
  recurring REAL,
  vague REAL,
  photo_status TEXT NOT NULL DEFAULT 'none' CHECK (photo_status IN ('none','pending','ready','failed','blocked_safe')),
  photo_subject TEXT,
  photo_model TEXT,
  photo_attempts INTEGER NOT NULL DEFAULT 0,
  use_count INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  last_used_at INTEGER NOT NULL
);
CREATE VIRTUAL TABLE catalog_fts USING fts5(
  name_en, canonical_key UNINDEXED,
  tokenize='unicode61 remove_diacritics 2'
);

CREATE TABLE catalog_aliases (
  alias_key TEXT PRIMARY KEY,
  canonical_key TEXT NOT NULL REFERENCES catalog_items(canonical_key),
  display_name TEXT NOT NULL,
  language TEXT NOT NULL,
  brand TEXT,
  photo_safe INTEGER NOT NULL DEFAULT 1,
  created_at INTEGER NOT NULL
);
CREATE INDEX idx_alias_canonical ON catalog_aliases(canonical_key);

CREATE TABLE price_cache (
  canonical_key TEXT NOT NULL,
  country TEXT NOT NULL,
  currency TEXT NOT NULL,
  currency_exp INTEGER NOT NULL,
  basis_value REAL NOT NULL,
  basis_unit TEXT NOT NULL,
  piece_g REAL,
  low_minor INTEGER NOT NULL,
  typ_minor INTEGER NOT NULL,
  high_minor INTEGER NOT NULL,
  confidence REAL NOT NULL,
  model TEXT NOT NULL,
  prompt_version TEXT NOT NULL,
  checked_at INTEGER NOT NULL,
  PRIMARY KEY (canonical_key, country)
);

CREATE TABLE alt_cache (
  canonical_key TEXT NOT NULL,
  country TEXT NOT NULL,
  alt_json TEXT NOT NULL,
  votes_up INTEGER NOT NULL DEFAULT 0,
  votes_down INTEGER NOT NULL DEFAULT 0,
  checked_at INTEGER NOT NULL,
  PRIMARY KEY (canonical_key, country)
);

CREATE TABLE aisle_feedback (
  canonical_key TEXT NOT NULL,
  house_id TEXT NOT NULL,
  aisle_id TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (canonical_key, house_id)
);

CREATE TABLE starter_catalog (
  country TEXT NOT NULL,
  language TEXT NOT NULL,
  json TEXT NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (country, language)
);
