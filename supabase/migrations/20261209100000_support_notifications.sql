BEGIN;
SET LOCAL search_path = booking_app, pg_catalog;
SET LOCAL lock_timeout = '10s';
DO $$ BEGIN
 IF (SELECT count(*) FROM booking_app.schema_migrations WHERE name IN
   ('20261023100000_admin_panel.sql','20261103140000_notification_kinds_combined.sql')) <> 2 THEN
  RAISE EXCEPTION 'Apply 20261023100000_admin_panel.sql and 20261103140000_notification_kinds_combined.sql first.';
 END IF;
END $$;
-- Support reply and status alerts reuse the private push outbox. The only recipient is the
-- member who opened the ticket (checked again at send time in the dispatcher).
ALTER TABLE booking_notification_events
 ADD COLUMN ticket_id uuid REFERENCES support_tickets(id) ON DELETE CASCADE,
 ADD COLUMN support_details jsonb,
 DROP CONSTRAINT booking_notification_events_kind_check,
 DROP CONSTRAINT notification_event_source_check;
ALTER TABLE booking_notification_events
 ADD CONSTRAINT booking_notification_events_kind_check CHECK(kind IN (
  'created','cancelled','rescheduled','staff_cash_collected','subscription_fee_due','call_wallet_low','call_wallet_empty',
  'support_reply','support_status')),
 ADD CONSTRAINT notification_event_source_check CHECK(
  (kind IN ('created','cancelled','rescheduled') AND history_id IS NOT NULL AND booking_id IS NOT NULL
   AND business_id IS NOT NULL AND resource_id IS NOT NULL AND settlement_id IS NULL AND cash_details IS NULL
   AND admission_id IS NULL AND due_on IS NULL AND fee_details IS NULL AND wallet_details IS NULL
   AND ticket_id IS NULL AND support_details IS NULL)
  OR
  (kind='staff_cash_collected' AND settlement_id IS NOT NULL AND history_id IS NULL AND booking_id IS NULL
   AND business_id IS NULL AND resource_id IS NULL AND cash_details IS NOT NULL AND jsonb_typeof(cash_details)='object'
   AND admission_id IS NULL AND due_on IS NULL AND fee_details IS NULL AND wallet_details IS NULL
   AND ticket_id IS NULL AND support_details IS NULL)
  OR
  (kind='subscription_fee_due' AND admission_id IS NOT NULL AND due_on IS NOT NULL
   AND business_id IS NOT NULL AND resource_id IS NOT NULL AND history_id IS NULL AND booking_id IS NULL
   AND settlement_id IS NULL AND cash_details IS NULL AND wallet_details IS NULL
   AND fee_details IS NOT NULL AND jsonb_typeof(fee_details)='object'
   AND ticket_id IS NULL AND support_details IS NULL)
  OR
  (kind IN ('call_wallet_low','call_wallet_empty') AND history_id IS NULL AND booking_id IS NULL AND business_id IS NULL
   AND resource_id IS NULL AND settlement_id IS NULL AND cash_details IS NULL
   AND admission_id IS NULL AND due_on IS NULL AND fee_details IS NULL
   AND wallet_details IS NOT NULL AND jsonb_typeof(wallet_details)='object'
   AND ticket_id IS NULL AND support_details IS NULL)
  OR
  (kind IN ('support_reply','support_status') AND ticket_id IS NOT NULL AND support_details IS NOT NULL
   AND jsonb_typeof(support_details)='object' AND history_id IS NULL AND booking_id IS NULL AND business_id IS NULL
   AND resource_id IS NULL AND settlement_id IS NULL AND cash_details IS NULL
   AND admission_id IS NULL AND due_on IS NULL AND fee_details IS NULL AND wallet_details IS NULL)
 );
CREATE INDEX booking_notification_events_ticket_idx ON booking_notification_events(ticket_id) WHERE ticket_id IS NOT NULL;
INSERT INTO booking_app.schema_migrations(name) VALUES ('20261209100000_support_notifications.sql');
COMMIT;
