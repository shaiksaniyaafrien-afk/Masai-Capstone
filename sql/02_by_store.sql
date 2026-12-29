-- 02_by_store.sql
-- Purpose: Store-level cancellation metrics by period, distinguishing reliable groups
--          (>= 20 orders in the period) from below-threshold groups (< 20 orders, never ranked),
--          including stores with zero orders via LEFT JOIN from stores.

WITH periods AS (
    SELECT 'Period 1 (Aug-Sep 2026)' AS period, '2026-08-01' AS start_date, '2026-09-30' AS end_date
    UNION ALL
    SELECT 'Period 2 (Oct-Nov 2026)', '2026-10-01', '2026-11-30'
),
store_period AS (
    SELECT
        p.period,
        s.store_code,
        s.store_name,
        s.city,
        s.store_type,
        s.date_opened,
        COUNT(o.order_id) AS orders,
        SUM(CASE WHEN o.status = 'delivered' THEN 1 ELSE 0 END) AS delivered,
        SUM(CASE WHEN o.status = 'cancelled' THEN 1 ELSE 0 END) AS cancelled,
        CASE
            WHEN COUNT(o.order_id) = 0 THEN NULL
            ELSE ROUND(SUM(CASE WHEN o.status = 'cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(o.order_id), 1)
        END AS rate_pct,
        SUM(CASE WHEN o.status = 'cancelled' THEN o.order_value ELSE 0 END) AS value_lost_inr,
        SUM(CASE WHEN o.status = 'delivered' THEN o.order_value ELSE 0 END) AS delivered_revenue_inr,
        CASE
            WHEN COUNT(o.order_id) >= 20 THEN 'Reliable (>=20)'
            ELSE 'Below threshold (<20, not ranked)'
        END AS reliability_flag
    FROM stores s
    CROSS JOIN periods p
    LEFT JOIN orders o
        ON o.store_code = s.store_code
       AND o.order_date BETWEEN p.start_date AND p.end_date
    GROUP BY
        p.period, s.store_code, s.store_name, s.city, s.store_type, s.date_opened
)
SELECT
    period,
    store_code,
    store_name,
    city,
    store_type,
    date_opened,
    orders,
    delivered,
    cancelled,
    rate_pct,
    value_lost_inr,
    delivered_revenue_inr,
    reliability_flag
FROM store_period
ORDER BY
    period,
    CASE WHEN orders >= 20 THEN 0 ELSE 1 END,
    rate_pct DESC,
    store_code;
