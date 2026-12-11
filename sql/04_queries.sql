SET search_path TO service_center, public;

SELECT order_id, accepted_date, status, employee_id
FROM orders
WHERE status IN ('принят','выполняется')
  AND accepted_date BETWEEN DATE '2026-12-01' AND DATE '2026-12-10'
ORDER BY accepted_date;

SELECT client_id, full_name, phone FROM clients WHERE full_name ILIKE '%Иван%'
UNION ALL
SELECT device_id, kind || ' ' || model, serial_no FROM devices WHERE model ILIKE '%IdeaPad%';

SELECT o.order_id, c.full_name AS client, d.kind || ' ' || d.model AS device,
       e.full_name AS employee, o.status
FROM orders o
JOIN devices   d ON d.device_id   = o.device_id
JOIN clients   c ON c.client_id   = d.client_id
JOIN employees e ON e.employee_id = o.employee_id
ORDER BY o.order_id
LIMIT 20;

SELECT c.client_id, c.full_name, COUNT(o.order_id) AS orders_count
FROM clients c
LEFT JOIN devices d ON d.client_id = c.client_id
LEFT JOIN orders  o ON o.device_id = d.device_id
GROUP BY c.client_id, c.full_name
ORDER BY orders_count DESC, c.client_id;

SELECT o.order_id, SUM(oi.quantity * oi.price_at_sale) AS total
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id
ORDER BY total DESC;

SELECT e.employee_id, e.full_name, COUNT(*) AS completed_cnt
FROM employees e
JOIN orders o ON o.employee_id = e.employee_id
WHERE o.status = 'завершён'
GROUP BY e.employee_id, e.full_name
HAVING COUNT(*) >= 3
ORDER BY completed_cnt DESC;

WITH totals AS (
    SELECT order_id, SUM(quantity * price_at_sale) AS total
    FROM order_items
    GROUP BY order_id
)
SELECT order_id, total
FROM totals
WHERE total > (SELECT AVG(total) FROM totals)
ORDER BY total DESC;

SELECT order_id, accepted_date, planned_date, status
FROM orders
WHERE status IN ('принят','выполняется')
  AND planned_date IS NOT NULL
  AND planned_date < DATE '2026-12-11'
ORDER BY planned_date;

SELECT s.service_id, s.name, SUM(oi.quantity) AS qty
FROM order_items oi
JOIN services s ON s.service_id = oi.service_id
GROUP BY s.service_id, s.name
ORDER BY qty DESC
LIMIT 5;

SELECT
    COUNT(*) FILTER (WHERE status = 'принят')     AS принят,
    COUNT(*) FILTER (WHERE status = 'выполняется') AS выполняется,
    COUNT(*) FILTER (WHERE status = 'завершён')    AS завершён,
    COUNT(*) FILTER (WHERE status = 'отменён')     AS отменён,
    COALESCE(SUM(CASE WHEN status = 'завершён' THEN t.total END), 0) AS завершён_стоимость
FROM orders o
LEFT JOIN (
    SELECT order_id, SUM(quantity * price_at_sale) AS total
    FROM order_items GROUP BY order_id
) t ON t.order_id = o.order_id
WHERE o.accepted_date >= DATE '2026-12-01'
  AND o.accepted_date <  DATE '2027-01-01';
