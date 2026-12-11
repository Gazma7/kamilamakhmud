SET search_path TO service_center, public;

SELECT count(*) FROM clients;
INSERT INTO orders (device_id, employee_id, accepted_date, status) 
VALUES (1, 2, current_date, 'принят');
UPDATE orders SET status = 'выполняется' WHERE order_id = (SELECT MAX(order_id) FROM orders);
