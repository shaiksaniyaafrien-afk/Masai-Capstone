-- 01_periods.sql
-- Purpose: Order counts, cancellations, cancellation rate (%), value lost, and delivered revenue
--          by period, plus a total row and reconciliation checks against CLEANING.md control totals.
-- Period 1: 2026-08-01 to 2026-09-30 | Period 2: 2026-10-01 to 2026-11-30 (set by order_date).

WITH period_orders AS (
    SELECT
        CASE
            WHEN order_date BETWEEN '2026-08-01' AND '2026-09-30' THEN 'Period 1 (Aug-Sep 2026)'
            WHEN order_date BETWEEN '2026-10-01' AND '2026-11-30' THEN 'Period 2 (Oct-Nov 2026)'
            ELSE 'Out of scope'
        END AS period,
        status,
        order_value
    FROM orders
),
summary AS (
    SELECT
        period,
        COUNT(*) AS orders,
        SUM(CASE WHEN status = 'delivered' THEN 1 ELSE 0 END) AS delivered,
        SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) AS cancelled,
        ROUND(SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS rate_pct,
        SUM(CASE WHEN status = 'cancelled' THEN order_value ELSE 0 END) AS value_lost_inr,
        SUM(CASE WHEN status = 'delivered' THEN order_value ELSE 0 END) AS delivered_revenue_inr,
        SUM(order_value) AS total_value_inr
    FROM period_orders
    GROUP BY period
)
SELECT
    period,
    orders,
    delivered,
    cancelled,
    rate_pct,
    value_lost_inr,
    delivered_revenue_inr,
    total_value_inr
FROM summary
UNION ALL
SELECT
    'Total (All Clean Orders)' AS period,
    SUM(orders),
    SUM(delivered),
    SUM(cancelled),
    ROUND(SUM(cancelled) * 100.0 / SUM(orders), 1),
    SUM(value_lost_inr),
    SUM(delivered_revenue_inr),
    SUM(total_value_inr)
FROM summary
UNION ALL
SELECT
    'Diff vs CLEANING.md Control' AS period,
    SUM(orders) - 1587,
    SUM(delivered) - 1425,
    SUM(cancelled) - 162,
    ROUND(ROUND(SUM(cancelled) * 100.0 / SUM(orders), 1) - 10.2, 1),
    SUM(value_lost_inr) - 133486,
    SUM(delivered_revenue_inr) - 1249809,
    SUM(total_value_inr) - 1383295
FROM summary;
