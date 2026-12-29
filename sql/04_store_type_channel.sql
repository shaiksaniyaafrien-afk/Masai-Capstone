-- 04_store_type_channel.sql
-- Purpose: Cancellation metrics by store_type, customer sign_up_channel, and period.
--          Unregistered orders are kept as a labelled non-channel row.

WITH tagged AS (
    SELECT
        CASE
            WHEN o.order_date BETWEEN '2026-08-01' AND '2026-09-30' THEN 'Period 1 (Aug-Sep 2026)'
            WHEN o.order_date BETWEEN '2026-10-01' AND '2026-11-30' THEN 'Period 2 (Oct-Nov 2026)'
            ELSE 'Out of scope'
        END AS period,
        s.store_type,
        COALESCE(c.sign_up_channel, 'unregistered (non-channel)') AS channel,
        CASE WHEN o.customer_id IS NULL THEN 0 ELSE 1 END AS is_registered_channel,
        o.status,
        o.order_value
    FROM orders o
    INNER JOIN stores s
        ON o.store_code = s.store_code
    LEFT JOIN customers c
        ON o.customer_id = c.customer_id
)
SELECT
    period,
    store_type,
    channel,
    COUNT(*) AS orders,
    SUM(CASE WHEN status = 'delivered' THEN 1 ELSE 0 END) AS delivered,
    SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) AS cancelled,
    ROUND(SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS rate_pct,
    SUM(CASE WHEN status = 'cancelled' THEN order_value ELSE 0 END) AS value_lost_inr,
    SUM(CASE WHEN status = 'delivered' THEN order_value ELSE 0 END) AS delivered_revenue_inr,
    CASE
        WHEN is_registered_channel = 0 THEN 'Non-channel (never ranked)'
        WHEN COUNT(*) >= 20 THEN 'Reliable (>=20)'
        ELSE 'Below threshold (<20, not ranked)'
    END AS reliability_flag
FROM tagged
GROUP BY period, store_type, channel, is_registered_channel
ORDER BY
    period,
    store_type,
    CASE WHEN is_registered_channel = 1 THEN 0 ELSE 1 END,
    rate_pct DESC,
    channel;
