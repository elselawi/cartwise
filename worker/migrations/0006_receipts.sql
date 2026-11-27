-- Receipt scanning and the price-change inbox.
ALTER TABLE purchase_history ADD COLUMN store_name TEXT;

CREATE TABLE receipts (
  id TEXT PRIMARY KEY,
  house_id TEXT NOT NULL REFERENCES houses(id) ON DELETE CASCADE,
  store_name TEXT,
  currency TEXT NOT NULL,
  total_minor INTEGER,
  purchased_at INTEGER NOT NULL,
  item_count INTEGER NOT NULL,
  image_count INTEGER NOT NULL,
  raw_json TEXT NOT NULL,
  created_by TEXT NOT NULL,
  created_at INTEGER NOT NULL
);
CREATE INDEX idx_receipts_house_time ON receipts(house_id, purchased_at DESC);

CREATE TABLE receipt_items (
  id TEXT PRIMARY KEY,
  receipt_id TEXT NOT NULL REFERENCES receipts(id) ON DELETE CASCADE,
  house_id TEXT NOT NULL REFERENCES houses(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  name_en TEXT NOT NULL,
  canonical_key TEXT NOT NULL,
  aisle_id TEXT NOT NULL,
  quantity REAL,
  unit TEXT,
  total_minor INTEGER NOT NULL,
  basis_value REAL,
  basis_unit TEXT,
  confidence REAL,
  created_at INTEGER NOT NULL
);
CREATE INDEX idx_receipt_items_house_key ON receipt_items(house_id, canonical_key);

CREATE TABLE price_alerts (
  id TEXT PRIMARY KEY,
  house_id TEXT NOT NULL REFERENCES houses(id) ON DELETE CASCADE,
  canonical_key TEXT NOT NULL,
  name TEXT NOT NULL,
  old_typ_minor INTEGER,
  new_typ_minor INTEGER NOT NULL,
  currency TEXT NOT NULL,
  currency_exp INTEGER NOT NULL,
  store_name TEXT,
  pct REAL,
  created_at INTEGER NOT NULL,
  seen_at INTEGER
);
CREATE INDEX idx_price_alerts_house_time ON price_alerts(house_id, created_at DESC);
