SET search_path TO service_center, public;

CREATE INDEX idx_order_items_order_id ON order_items(order_id);

CREATE INDEX idx_orders_accepted_date ON orders(accepted_date);

CREATE INDEX idx_orders_status_accepted_date ON orders(status, accepted_date);

ANALYZE orders;
ANALYZE order_items;
