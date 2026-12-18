CREATE TABLE bsc (
  variant_id           BIGINT PRIMARY KEY,
  product_name         TEXT,
  variant              TEXT,
  brand_line           TEXT,
  gender_target        TEXT,
  category             TEXT,
  subcategory          TEXT,
  size_per_item        NUMERIC,
  pack_count           INT,
  total_quantity       NUMERIC,
  quantity_unit        TEXT,
  blades_per_cartridge INT,
  mrp                  NUMERIC,
  selling_price        NUMERIC,
  discount_percent     NUMERIC,
  unit_price_basis     TEXT,
  unit_mrp             NUMERIC,
  unit_sp              NUMERIC,
  quantity_note        TEXT,
  store                TEXT,
  product_url          TEXT,
  date_collected       DATE
);


SELECT *
FROM bsc

CREATE TABLE bombae (LIKE bsc INCLUDING ALL);


SELECT COUNT(*)
FROM bombae



