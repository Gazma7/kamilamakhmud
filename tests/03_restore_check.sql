SET search_path TO service_center, public;

SELECT 'clients' AS table_name, count(*) AS rows FROM clients
UNION ALL SELECT 'devices', count(*) FROM devices
UNION ALL SELECT 'employees', count(*) FROM employees
UNION ALL SELECT 'services', count(*) FROM services
UNION ALL SELECT 'orders', count(*) FROM orders
UNION ALL SELECT 'order_items', count(*) FROM order_items
ORDER BY table_name;

SELECT tablename, indexname 
FROM pg_indexes 
WHERE schemaname = 'service_center'
ORDER BY tablename, indexname;

SELECT conrelid::regclass AS table_name, conname, pg_get_constraintdef(oid) 
FROM pg_constraint 
WHERE connamespace = 'service_center'::regnamespace
ORDER BY table_name, conname;
