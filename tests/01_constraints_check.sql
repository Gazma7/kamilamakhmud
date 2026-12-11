SET search_path TO service_center, public;

INSERT INTO devices (client_id, kind, model, serial_no) VALUES (9999, 'Тест', 'Тест', 'SN-9999');

UPDATE services SET price = -100 WHERE service_id = 1;

INSERT INTO clients (full_name, phone) VALUES ('Тест', '+79001110001');
