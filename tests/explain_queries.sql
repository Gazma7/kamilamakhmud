SET search_path TO service_center, public;

EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT order_id, accepted_date, status, employee_id
FROM orders
WHERE status IN ('принят', 'выполняется')
  AND accepted_date BETWEEN '2026-01-01' AND '2026-12-31'
ORDER BY accepted_date;

EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT o.order_id, o.accepted_date, SUM(oi.quantity * oi.price_at_sale) AS total_cost
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.accepted_date >= '2026-06-01'
GROUP BY o.order_id, o.accepted_date
ORDER BY total_cost DESC;
