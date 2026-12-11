SET search_path TO service_center, public;

INSERT INTO devices (client_id, kind, model, serial_no) 
VALUES (9999, 'Ноутбук', 'Тестовый', 'SN-ERR-01');

UPDATE services SET price = -500.00 WHERE service_id = 1;

UPDATE orders SET status = 'в процессе' WHERE order_id = 1;

UPDATE orders SET status = 'завершён', completed_date = NULL WHERE order_id = 1;

DELETE FROM services WHERE service_id = 1;
