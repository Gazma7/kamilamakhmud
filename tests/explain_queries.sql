SET search_path TO service_center, public;

EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, accepted_date, status
FROM orders
WHERE status = 'принят' AND accepted_date > '2026-10-01'
ORDER BY accepted_date;

EXPLAIN (ANALYZE, BUFFERS)
SELECT o.order_id, SUM(oi.quantity * oi.price_at_sale)
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id;
