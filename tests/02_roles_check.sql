SET search_path TO service_center, public;
SELECT count(*) FROM orders; 
UPDATE services SET price = 0 WHERE service_id = 1
