SET search_path TO service_center, public;

BEGIN;
INSERT INTO orders (device_id, employee_id, accepted_date, planned_date, status)
VALUES (1, 2, '2026-12-14', '2026-12-18', 'принят')
RETURNING order_id \gset

INSERT INTO order_items (order_id, service_id, quantity, price_at_sale)
VALUES (:order_id, 1, 1, 500.00), (:order_id, 4, 2, 1200.00);
COMMIT;

UPDATE orders
SET status = 'завершён', completed_date = '2026-12-15'
WHERE order_id = :order_id;

DELETE FROM order_items WHERE order_id = :order_id;
DELETE FROM orders WHERE order_id = :order_id;

BEGIN;
UPDATE services SET price = 99999.00 WHERE service_id = 1;
ROLLBACK;
SELECT price FROM services WHERE service_id = 1;
