-- 06_never_ordered.sql
-- Purpose: Count registered customers who have never placed an order.
--          First demonstrates the classic SQL NULL trap with NOT IN, then gives the corrected count.
-- Why they differ: orders.customer_id contains 54 NULL rows (unregistered buyers).
--                  In SQL three-valued logic, `x NOT IN (1001, ..., NULL)` evaluates to UNKNOWN
--                  for every non-matching row, so the NOT IN query returns 0 rows.

SELECT
    'NOT IN (buggy due to NULLs)' AS method,
    COUNT(*) AS never_ordered_customers
FROM customers
WHERE customer_id NOT IN (
    SELECT customer_id FROM orders
)
UNION ALL
SELECT
    'NOT EXISTS (corrected)' AS method,
    COUNT(*) AS never_ordered_customers
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
)
UNION ALL
SELECT
    'NOT IN filtering NULLs (cross-check)' AS method,
    COUNT(*) AS never_ordered_customers
FROM customers
WHERE customer_id NOT IN (
    SELECT customer_id
    FROM orders
    WHERE customer_id IS NOT NULL
);
