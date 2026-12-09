BEGIN;
SET LOCAL search_path = booking_app, pg_catalog;
SET LOCAL lock_timeout = '10s';
-- Fast customer directory paging/search. No customer data is changed.
CREATE INDEX IF NOT EXISTS customers_directory_key_idx
ON booking_app.customers (organization_id, (COALESCE(NULLIF(regexp_replace(phone, '[^0-9]', '', 'g'), ''), id::text)) COLLATE "C");
INSERT INTO booking_app.schema_migrations(name)
 VALUES ('20261207120000_customer_directory_search.sql')
 ON CONFLICT (name) DO NOTHING;
COMMIT;
