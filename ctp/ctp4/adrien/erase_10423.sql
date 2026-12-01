-- CTP 4, Exercise 4. PostgreSQL training database, request DSAR-2026-014.
-- Run with psql. Pass -v preview=on to verify the changes and roll them back.
\set ON_ERROR_STOP on
\if :{?preview}
\else
    \set preview off
\endif

BEGIN;

LOCK TABLE raw.customers, raw.orders, raw.order_items, raw.payments,
    raw.support_tickets, raw.marketing_campaign_export,
    analytics.customers, analytics.orders
IN SHARE ROW EXCLUSIVE MODE;

CREATE SCHEMA IF NOT EXISTS governance;

CREATE TABLE IF NOT EXISTS governance.erasure_log (
    run_id uuid NOT NULL,
    table_name text NOT NULL,
    action text NOT NULL,
    rows_affected bigint NOT NULL,
    executed_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (run_id, table_name)
);

CREATE TEMP TABLE erasure_run ON COMMIT DROP AS
SELECT gen_random_uuid() AS run_id;

DO $$
DECLARE
    account_ids CONSTANT text[] := ARRAY['10423', '11233'];
    analytics_ids CONSTANT integer[] := account_ids::integer[];
    this_run uuid := (SELECT run_id FROM erasure_run);
    email_keys text[];
    unique_accounts bigint;
    order_ids text[];
    affected bigint;
BEGIN
    SELECT count(DISTINCT customer_id),
           array_agg(DISTINCT nullif(lower(trim(email)), ''))
    INTO unique_accounts, email_keys
    FROM raw.customers
    WHERE customer_id = ANY(account_ids);

    IF unique_accounts <> 2
       OR cardinality(email_keys) IS DISTINCT FROM 1
       OR email_keys[1] IS NULL THEN
        RAISE EXCEPTION 'Account scope differs from the verified inventory';
    END IF;

    SELECT array_agg(DISTINCT order_id) INTO order_ids
    FROM raw.orders
    WHERE customer_id = ANY(account_ids);

    IF cardinality(order_ids) IS DISTINCT FROM 9
       OR array_position(order_ids, NULL) IS NOT NULL
       OR EXISTS (
           SELECT 1 FROM raw.orders
           WHERE order_id = ANY(order_ids)
             AND (customer_id IS NULL OR customer_id <> ALL(account_ids))
       ) THEN
        RAISE EXCEPTION 'Order scope differs from the verified inventory';
    END IF;

    DELETE FROM raw.marketing_campaign_export
    WHERE customer_id = ANY(account_ids) OR lower(trim(email)) = ANY(email_keys);
    GET DIAGNOSTICS affected = ROW_COUNT;
    INSERT INTO governance.erasure_log (run_id, table_name, action, rows_affected)
    VALUES (this_run, 'raw.marketing_campaign_export', 'DELETE', affected);

    DELETE FROM raw.support_tickets WHERE customer_id = ANY(account_ids);
    GET DIAGNOSTICS affected = ROW_COUNT;
    INSERT INTO governance.erasure_log (run_id, table_name, action, rows_affected)
    VALUES (this_run, 'raw.support_tickets', 'DELETE', affected);

    DELETE FROM raw.order_items WHERE order_id = ANY(order_ids);
    GET DIAGNOSTICS affected = ROW_COUNT;
    INSERT INTO governance.erasure_log (run_id, table_name, action, rows_affected)
    VALUES (this_run, 'raw.order_items', 'DELETE', affected);

    DELETE FROM raw.payments WHERE order_id = ANY(order_ids);
    GET DIAGNOSTICS affected = ROW_COUNT;
    INSERT INTO governance.erasure_log (run_id, table_name, action, rows_affected)
    VALUES (this_run, 'raw.payments', 'DELETE', affected);

    DELETE FROM analytics.orders WHERE customer_id = ANY(analytics_ids);
    GET DIAGNOSTICS affected = ROW_COUNT;
    INSERT INTO governance.erasure_log (run_id, table_name, action, rows_affected)
    VALUES (this_run, 'analytics.orders', 'DELETE', affected);

    DELETE FROM raw.orders WHERE customer_id = ANY(account_ids);
    GET DIAGNOSTICS affected = ROW_COUNT;
    INSERT INTO governance.erasure_log (run_id, table_name, action, rows_affected)
    VALUES (this_run, 'raw.orders', 'DELETE', affected);

    DELETE FROM analytics.customers WHERE customer_id = ANY(analytics_ids);
    GET DIAGNOSTICS affected = ROW_COUNT;
    INSERT INTO governance.erasure_log (run_id, table_name, action, rows_affected)
    VALUES (this_run, 'analytics.customers', 'DELETE', affected);

    DELETE FROM raw.customers WHERE customer_id = ANY(account_ids);
    GET DIAGNOSTICS affected = ROW_COUNT;
    INSERT INTO governance.erasure_log (run_id, table_name, action, rows_affected)
    VALUES (this_run, 'raw.customers', 'DELETE', affected);

    IF EXISTS (
        SELECT 1
        FROM (VALUES
            ('raw.customers', 2),
            ('raw.orders', 9),
            ('raw.order_items', 15),
            ('raw.payments', 9),
            ('raw.support_tickets', 2),
            ('raw.marketing_campaign_export', 1),
            ('analytics.customers', 2),
            ('analytics.orders', 9)
        ) AS inventory(table_name, row_count)
        LEFT JOIN governance.erasure_log AS log
          ON log.run_id = this_run AND log.table_name = inventory.table_name
        WHERE log.rows_affected IS DISTINCT FROM inventory.row_count
    ) THEN
        RAISE EXCEPTION 'Deleted row counts differ from the verified inventory';
    END IF;

    IF EXISTS (
        SELECT 1 FROM raw.customers WHERE customer_id = ANY(account_ids)
                                        OR lower(trim(email)) = ANY(email_keys)
        UNION ALL
        SELECT 1 FROM raw.orders WHERE customer_id = ANY(account_ids) OR order_id = ANY(order_ids)
        UNION ALL
        SELECT 1 FROM raw.order_items WHERE order_id = ANY(order_ids)
        UNION ALL
        SELECT 1 FROM raw.payments WHERE order_id = ANY(order_ids)
        UNION ALL
        SELECT 1 FROM raw.support_tickets WHERE customer_id = ANY(account_ids)
        UNION ALL
        SELECT 1 FROM raw.marketing_campaign_export
        WHERE customer_id = ANY(account_ids) OR lower(trim(email)) = ANY(email_keys)
        UNION ALL
        SELECT 1 FROM analytics.customers WHERE customer_id = ANY(analytics_ids)
        UNION ALL
        SELECT 1 FROM analytics.orders
        WHERE customer_id = ANY(analytics_ids) OR order_id = ANY(order_ids::integer[])
    ) THEN
        RAISE EXCEPTION 'Related rows remain in the PostgreSQL scope';
    END IF;
END $$;

SELECT run_id, table_name, action, rows_affected, executed_at
FROM governance.erasure_log
WHERE run_id = (SELECT run_id FROM erasure_run)
ORDER BY table_name;

\echo Verified all eight PostgreSQL tables. Zero matching rows in this transaction.
\if :preview
    ROLLBACK;
\else
    COMMIT;
\endif
