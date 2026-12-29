-- 08_extra_facts.sql
-- Purpose: Supporting queries for FACTS.md beyond sql/01 to sql/07.

-- E1: Period change in percentage points (Period 2 rounded rate minus Period 1 rounded rate)
WITH rates AS (
    SELECT
        ROUND(SUM(CASE WHEN order_date BETWEEN '2026-08-01' AND '2026-09-30' AND status = 'cancelled' THEN 1 ELSE 0 END) * 100.0
            / SUM(CASE WHEN order_date BETWEEN '2026-08-01' AND '2026-09-30' THEN 1 ELSE 0 END), 1) AS p1_rate,
        ROUND(SUM(CASE WHEN order_date BETWEEN '2026-10-01' AND '2026-11-30' AND status = 'cancelled' THEN 1 ELSE 0 END) * 100.0
            / SUM(CASE WHEN order_date BETWEEN '2026-10-01' AND '2026-11-30' THEN 1 ELSE 0 END), 1) AS p2_rate
    FROM orders
)
SELECT 'E1_period_change' AS check_id, p1_rate, p2_rate, ROUND(p2_rate - p1_rate, 1) AS change_pts FROM rates;

-- E2: Website orders per dark store (mean of the reliable dark stores' own counts, each period)
WITH ds_web AS (
    SELECT
        CASE
            WHEN o.order_date BETWEEN '2026-08-01' AND '2026-09-30' THEN 'Period 1 (Aug-Sep 2026)'
            WHEN o.order_date BETWEEN '2026-10-01' AND '2026-11-30' THEN 'Period 2 (Oct-Nov 2026)'
        END AS period,
        s.store_code,
        s.store_name,
        COUNT(*) AS total_orders,
        SUM(CASE WHEN c.sign_up_channel = 'website' THEN 1 ELSE 0 END) AS website_orders
    FROM orders o
    INNER JOIN stores s ON o.store_code = s.store_code
    LEFT JOIN customers c ON o.customer_id = c.customer_id
    WHERE s.store_type = 'Dark Store'
    GROUP BY period, s.store_code, s.store_name
    HAVING COUNT(*) >= 20
)
SELECT
    'E2_web_orders_per_dark_store' AS check_id,
    period,
    COUNT(*) AS reliable_dark_stores,
    SUM(website_orders) AS total_website_orders,
    ROUND(AVG(website_orders), 2) AS mean_website_orders_per_dark_store
FROM ds_web
GROUP BY period
ORDER BY period;

-- E2b: Individual reliable dark stores' website order counts (for auditability)
SELECT
    'E2b_dark_store_web_detail' AS check_id,
    CASE
        WHEN o.order_date BETWEEN '2026-08-01' AND '2026-09-30' THEN 'Period 1 (Aug-Sep 2026)'
        WHEN o.order_date BETWEEN '2026-10-01' AND '2026-11-30' THEN 'Period 2 (Oct-Nov 2026)'
    END AS period,
    s.store_code,
    s.store_name,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN c.sign_up_channel = 'website' THEN 1 ELSE 0 END) AS website_orders,
    ROUND(SUM(CASE WHEN c.sign_up_channel = 'website' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS website_share_pct
FROM orders o
INNER JOIN stores s ON o.store_code = s.store_code
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE s.store_type = 'Dark Store'
GROUP BY period, s.store_code, s.store_name
HAVING COUNT(*) >= 20
ORDER BY period, website_orders DESC, s.store_code;

-- E3: Vijayawada Central (051) website orders against its other orders, by period
SELECT
    'E3_vijayawada_central_mix' AS check_id,
    CASE
        WHEN o.order_date BETWEEN '2026-08-01' AND '2026-09-30' THEN 'Period 1 (Aug-Sep 2026)'
        WHEN o.order_date BETWEEN '2026-10-01' AND '2026-11-30' THEN 'Period 2 (Oct-Nov 2026)'
    END AS period,
    CASE WHEN c.sign_up_channel = 'website' THEN 'website' ELSE 'other (app, referral, unregistered)' END AS segment,
    COUNT(*) AS orders,
    SUM(CASE WHEN o.status = 'cancelled' THEN 1 ELSE 0 END) AS cancelled,
    ROUND(SUM(CASE WHEN o.status = 'cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS rate_pct,
    SUM(CASE WHEN o.status = 'cancelled' THEN o.order_value ELSE 0 END) AS value_lost_inr
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE o.store_code = '051'
GROUP BY period, segment
ORDER BY period, segment;

-- E4: Period 2 orders outside dark-store website
SELECT
    'E4_p2_outside_ds_web' AS check_id,
    COUNT(*) AS orders,
    SUM(CASE WHEN o.status = 'cancelled' THEN 1 ELSE 0 END) AS cancelled,
    ROUND(SUM(CASE WHEN o.status = 'cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS rate_pct,
    SUM(CASE WHEN o.status = 'cancelled' THEN o.order_value ELSE 0 END) AS value_lost_inr,
    SUM(CASE WHEN o.status = 'delivered' THEN o.order_value ELSE 0 END) AS delivered_revenue_inr
FROM orders o
INNER JOIN stores s ON o.store_code = s.store_code
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
  AND NOT (s.store_type = 'Dark Store' AND COALESCE(c.sign_up_channel, '') = 'website');

-- E5: Period 2 value lost in dark-store website orders (and share of total P2 value lost)
WITH p2_seg AS (
    SELECT
        CASE WHEN s.store_type = 'Dark Store' AND COALESCE(c.sign_up_channel, '') = 'website'
             THEN 'dark_store_website' ELSE 'other' END AS seg,
        COUNT(*) AS orders,
        SUM(CASE WHEN o.status = 'cancelled' THEN 1 ELSE 0 END) AS cancelled,
        SUM(CASE WHEN o.status = 'cancelled' THEN o.order_value ELSE 0 END) AS value_lost_inr
    FROM orders o
    INNER JOIN stores s ON o.store_code = s.store_code
    LEFT JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
    GROUP BY seg
)
SELECT
    'E5_p2_ds_web_value_lost' AS check_id,
    seg,
    orders,
    cancelled,
    ROUND(cancelled * 100.0 / orders, 1) AS rate_pct,
    value_lost_inr,
    ROUND(value_lost_inr * 100.0 / (SELECT SUM(value_lost_inr) FROM p2_seg), 1) AS share_of_p2_value_lost_pct
FROM p2_seg
ORDER BY seg;

-- E6: Opening dates of stores below the 20-order threshold in Period 2 (and Period 1)
SELECT
    'E6_below_line_opening_dates' AS check_id,
    s.store_code,
    s.store_name,
    s.city,
    s.store_type,
    s.date_opened,
    SUM(CASE WHEN o.order_date BETWEEN '2026-08-01' AND '2026-09-30' THEN 1 ELSE 0 END) AS p1_orders,
    SUM(CASE WHEN o.order_date BETWEEN '2026-10-01' AND '2026-11-30' THEN 1 ELSE 0 END) AS p2_orders
FROM stores s
LEFT JOIN orders o ON o.store_code = s.store_code
GROUP BY s.store_code, s.store_name, s.city, s.store_type, s.date_opened
HAVING p1_orders < 20 OR p2_orders < 20
ORDER BY s.store_code;

-- E7: Mean ratings per period over rated delivered orders
SELECT
    'E7_mean_ratings' AS check_id,
    CASE
        WHEN order_date BETWEEN '2026-08-01' AND '2026-09-30' THEN 'Period 1 (Aug-Sep 2026)'
        WHEN order_date BETWEEN '2026-10-01' AND '2026-11-30' THEN 'Period 2 (Oct-Nov 2026)'
    END AS period,
    COUNT(*) AS rated_delivered_orders,
    ROUND(AVG(rating), 2) AS mean_rating
FROM orders
WHERE status = 'delivered'
  AND rating IS NOT NULL
GROUP BY period
ORDER BY period;

-- E8: Cancelled orders with a delivery date
SELECT
    'E8_cancelled_with_delivery_date' AS check_id,
    COUNT(*) AS cancelled_with_delivery_date
FROM orders
WHERE status = 'cancelled'
  AND delivery_date IS NOT NULL;

-- E9: Scope line (date bounds, entity counts)
SELECT
    'E9_scope' AS check_id,
    MIN(order_date) AS min_order_date,
    MAX(order_date) AS max_order_date,
    COUNT(*) AS clean_orders,
    (SELECT COUNT(*) FROM stores) AS total_stores,
    (SELECT COUNT(DISTINCT city) FROM stores) AS total_cities,
    (SELECT COUNT(*) FROM customers) AS registered_customers,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS unregistered_orders
FROM orders;

-- E10: Additional cross-check — Period 1 dark-store website orders (for context/comparison)
SELECT
    'E10_p1_ds_web_vs_other' AS check_id,
    CASE WHEN s.store_type = 'Dark Store' AND COALESCE(c.sign_up_channel, '') = 'website'
         THEN 'dark_store_website' ELSE 'other' END AS seg,
    COUNT(*) AS orders,
    SUM(CASE WHEN o.status = 'cancelled' THEN 1 ELSE 0 END) AS cancelled,
    ROUND(SUM(CASE WHEN o.status = 'cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS rate_pct,
    SUM(CASE WHEN o.status = 'cancelled' THEN o.order_value ELSE 0 END) AS value_lost_inr
FROM orders o
INNER JOIN stores s ON o.store_code = s.store_code
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_date BETWEEN '2026-08-01' AND '2026-09-30'
GROUP BY seg
ORDER BY seg;
