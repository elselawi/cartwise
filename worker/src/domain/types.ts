export interface HouseDb {
  id: string;
  name: string;
  owner_id: string;
  country_code: string;
  city_geoname_id: number;
  city_name: string;
  currency: string;
  currency_exp: number;
  language: string;
  timezone: string;
  profile_json: string;
  diet_json: string;
  settings_json: string;
  ai_budget_usd_micros: number;
  ai_state: 'no_key' | 'ok' | 'key_error' | 'paused_budget';
  seq: number;
  clocks: string;
  created_at: number;
  updated_at: number;
  last_active_at: number;
  deleted_at: number | null;
}

export interface MemberDb {
  house_id: string;
  user_id: string;
  role: 'owner' | 'member';
  joined_at: number;
  seq: number;
  clocks: string;
  removed_at: number | null;
}

export interface ListDb {
  id: string;
  house_id: string;
  name: string;
  emoji: string;
  sort: number;
  clocks: string;
  seq: number;
  created_at: number;
  updated_at: number;
  deleted_at: number | null;
}

export interface StoreDb {
  id: string;
  house_id: string;
  name: string;
  section_order: string;
  trips_learned: number;
  last_used_at: number | null;
  clocks: string;
  seq: number;
  created_at: number;
  updated_at: number;
  deleted_at: number | null;
}

export interface ItemDb {
  id: string;
  house_id: string;
  list_id: string;
  raw_text: string;
  name: string;
  name_source: 'raw' | 'ai' | 'user';
  name_en: string | null;
  canonical_key: string | null;
  quantity: number | null;
  unit: string | null;
  note: string | null;
  aisle_id: string;
  aisle_source: 'local' | 'jev' | 'llm' | 'crowd' | 'user';
  aisle_conf: number | null;
  importance: number | null;
  importance_level: 'nice' | 'should' | 'must' | null;
  importance_source: 'jev' | 'llm' | 'user' | 'rule' | null;
  price_typ_minor: number | null;
  price_low_minor: number | null;
  price_high_minor: number | null;
  price_basis_value: number | null;
  price_basis_unit: string | null;
  price_piece_g: number | null;
  price_source: 'ai' | 'history' | 'user' | null;
  price_conf: number | null;
  alt_json: string | null;
  dup_of: string | null;
  photo_key: string | null;
  photo_source: 'catalog' | 'user' | null;
  status: 'open' | 'checked' | 'not_found';
  checked_by: string | null;
  checked_at: number | null;
  price_paid_minor: number | null;
  trip_id: string | null;
  enrich_state: 'none' | 'pending' | 'done' | 'blocked' | 'paused_budget' | 'failed';
  enrich_attempts: number;
  needs_clarification: number;
  diet_conflict: number;
  created_by: string;
  clocks: string;
  seq: number;
  created_at: number;
  updated_at: number;
  deleted_at: number | null;
}

export interface TripDb {
  id: string;
  house_id: string;
  store_id: string | null;
  list_id: string | null;
  status: 'active' | 'finished' | 'cancelled';
  started_by: string;
  started_at: number;
  ended_at: number | null;
  budget_minor: number | null;
  est_total_minor: number | null;
  actual_total_minor: number | null;
  items_bought: number | null;
  items_missing: number | null;
  claims: string;
  check_order: string;
  clocks: string;
  seq: number;
  created_at: number;
  updated_at: number;
  deleted_at: number | null;
}

export interface HistoryDb {
  id: string;
  house_id: string;
  canonical_key: string;
  name: string;
  aisle_id: string;
  quantity: number | null;
  unit: string | null;
  price_paid_minor: number | null;
  price_basis_value: number | null;
  price_basis_unit: string | null;
  currency: string;
  currency_exp: number;
  bought_at: number;
  trip_id: string | null;
  seq: number;
}

export interface PrefDb {
  house_id: string;
  canonical_key: string;
  preferred_brand: string | null;
  alt_dismissed_at: number | null;
  restock_snoozed_until: number | null;
  clocks: string;
  seq: number;
  updated_at: number;
}

export interface UserRow {
  id: string;
  email: string;
  email_verified_at: number | null;
  password_hash: string;
  google_sub?: string | null;
  display_name: string;
  color: string;
  locale: string;
  created_at: number;
  deleted_at: number | null;
}

export interface HouseSettings {
  photos: boolean;
  prices: boolean;
  altHints: boolean;
  aiAutocomplete: boolean;
  tripBudgetMinor: number | null;
}

export interface HouseProfile {
  adults: number;
  children: number;
  babies: number;
  pets: number;
}

export const DEFAULT_SETTINGS: HouseSettings = {
  photos: true,
  prices: true,
  altHints: true,
  aiAutocomplete: true,
  tripBudgetMinor: null,
};

export const DEFAULT_PROFILE: HouseProfile = { adults: 2, children: 0, babies: 0, pets: 0 };
