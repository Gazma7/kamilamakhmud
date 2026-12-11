SET search_path TO service_center, public;

INSERT INTO clients (full_name, phone, email)
SELECT 
    'Клиент ' || i, 
    '+7900' || LPAD(i::text, 7, '0'), 
    'client' || i || '@example.com'
FROM generate_series(100, 2099) AS i;

INSERT INTO devices (client_id, kind, model, serial_no)
SELECT 
    (SELECT client_id FROM clients ORDER BY random() LIMIT 1),
    'Устройство',
    'Модель ' || i,
    'SN-' || i
FROM generate_series(2000, 4999) AS i;

INSERT INTO orders (device_id, employee_id, accepted_date, planned_date, completed_date, status)
SELECT 
    (SELECT device_id FROM devices ORDER BY random() LIMIT 1),
    (SELECT employee_id FROM employees ORDER BY random() LIMIT 1),
    DATE '2026-01-01' + (random() * 300)::int,
    DATE '2026-01-01' + (random() * 300)::int,
    CASE WHEN random() > 0.5 THEN DATE '2026-01-01' + (random() * 300)::int ELSE NULL END,
    CASE (random() * 3)::int 
        WHEN 0 THEN 'принят' 
        WHEN 1 THEN 'выполняется' 
        WHEN 2 THEN 'завершён' 
        ELSE 'отменён' 
    END
FROM generate_series(1, 10000);

INSERT INTO order_items (order_id, service_id, quantity, price_at_sale)
SELECT 
    o.order_id,
    (SELECT service_id FROM services ORDER BY random() LIMIT 1),
    (random() * 3 + 1)::int,
    (random() * 5000 + 100)::numeric(12,2)
FROM orders o
CROSS JOIN generate_series(1, 2);
