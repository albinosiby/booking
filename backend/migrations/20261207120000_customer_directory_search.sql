-- Fast customer directory paging/search: lets the directory query walk customers
-- in phone-key order and stop after one page. No data is changed.
CREATE INDEX IF NOT EXISTS customers_directory_key_idx
ON customers (organization_id, (COALESCE(NULLIF(regexp_replace(phone, '[^0-9]', '', 'g'), ''), id::text)) COLLATE "C");
