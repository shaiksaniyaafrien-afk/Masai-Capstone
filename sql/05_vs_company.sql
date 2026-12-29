-- 05_vs_company.sql
-- Purpose: Use a CTE to find reliable Period 2 stores (>= 20 orders) whose cancellation rate
--          is above the cluster's overall Period 2 cancellation rate (over all Period 2 orders),
--          showing the cluster rate beside each store.

WITH cluster_p2 AS (
    SELECT
        COUNT(*) AS cluster_orders,
        SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) AS cluster_cancelled,
        ROUND(SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS cluster_rate_pct
    FROM orders
    WHERE order_date BETWEEN '2026-10-01' AND '2026-11-30'
),
store_p2 AS (
    SELECT
        s.store_code,
        s.store_name,
        s.city,
        s.store_type,
        COUNT(o.order_id) AS orders,
        SUM(CASE WHEN o.status = 'cancelled' THEN 1 ELSE 0 END) AS cancelled,
        ROUND(SUM(CASE WHEN o.status = 'cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(o.order_id), 1) AS store_rate_pct,
        SUM(CASE WHEN o.status = 'cancelled' THEN o.order_value ELSE 0 END) AS value_lost_inr
    FROM stores s
    INNER JOIN orders o
        ON o.store_code = s.store_code
       AND o.order_date BETWEEN '2026-10-01' AND '2026-11-30'
    GROUP BY s.store_code, s.store_name, s.city, s.store_type
    HAVING COUNT(o.order_id) >= 20
)
SELECT
    sp.store_code,
    sp.store_name,
    sp.city,
    sp.store_type,
    sp.orders,
    sp.cancelled,
    sp.store_rate_pct,
    cp.cluster_rate_pct,
    ROUND(sp.store_rate_pct - cp.cluster_rate_pct, 1) AS diff_vs_cluster_pts,
    sp.value_lost_inr
FROM store_p2 sp
CROSS JOIN cluster_p2 cp
WHERE sp.store_rate_pct > cp.cluster_rate_pct
ORDER BY sp.store_rate_pct DESC, sp.store_code;
