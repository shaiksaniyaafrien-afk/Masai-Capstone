-- 07_high_spenders.sql
-- Purpose: Identify registered customers whose total delivered spend across all clean orders
--          is strictly above the average delivered spend (averaged over registered customers
--          with at least one delivered order), using a table subquery.

-- Part A: Summary metrics (average delivered spend and count of customers above it)
SELECT
    ROUND(avg_tbl.avg_delivered_spend, 2) AS average_delivered_spend_inr,
    avg_tbl.customers_with_delivered AS customers_with_delivered_order,
    COUNT(*) AS customers_above_average
FROM (
    SELECT
        customer_id,
        SUM(order_value) AS delivered_spend_inr
    FROM orders
    WHERE status = 'delivered'
      AND customer_id IS NOT NULL
    GROUP BY customer_id
) cs
CROSS JOIN (
    SELECT
        AVG(delivered_spend_inr) AS avg_delivered_spend,
        COUNT(*) AS customers_with_delivered
    FROM (
        SELECT
            customer_id,
            SUM(order_value) AS delivered_spend_inr
        FROM orders
        WHERE status = 'delivered'
          AND customer_id IS NOT NULL
        GROUP BY customer_id
    ) per_cust
) avg_tbl
WHERE cs.delivered_spend_inr > avg_tbl.avg_delivered_spend
GROUP BY avg_tbl.avg_delivered_spend, avg_tbl.customers_with_delivered;

-- Part B: Top 10 highest-spending registered customers (for inspection)
SELECT
    cs.customer_id,
    c.customer_name,
    c.sign_up_channel,
    cs.delivered_orders,
    cs.delivered_spend_inr,
    ROUND(avg_tbl.avg_delivered_spend, 2) AS average_delivered_spend_inr,
    ROUND(cs.delivered_spend_inr - avg_tbl.avg_delivered_spend, 2) AS above_avg_inr
FROM (
    SELECT
        customer_id,
        COUNT(*) AS delivered_orders,
        SUM(order_value) AS delivered_spend_inr
    FROM orders
    WHERE status = 'delivered'
      AND customer_id IS NOT NULL
    GROUP BY customer_id
) cs
INNER JOIN customers c
    ON c.customer_id = cs.customer_id
CROSS JOIN (
    SELECT AVG(delivered_spend_inr) AS avg_delivered_spend
    FROM (
        SELECT SUM(order_value) AS delivered_spend_inr
        FROM orders
        WHERE status = 'delivered'
          AND customer_id IS NOT NULL
        GROUP BY customer_id
    )
) avg_tbl
WHERE cs.delivered_spend_inr > avg_tbl.avg_delivered_spend
ORDER BY cs.delivered_spend_inr DESC, cs.customer_id
LIMIT 10;
