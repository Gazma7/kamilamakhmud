SET search_path TO service_center, public;

CREATE ROLE makhmudova_operator LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOINHERIT;
CREATE ROLE makhmudova_observer LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOINHERIT;

REVOKE ALL ON DATABASE service_center_Makhmudova FROM PUBLIC;
GRANT CONNECT ON DATABASE service_center_Makhmudova TO makhmudova_operator, makhmudova_observer;

REVOKE ALL ON SCHEMA service_center FROM PUBLIC;
GRANT USAGE ON SCHEMA service_center TO makhmudova_operator, makhmudova_observer;

GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO makhmudova_observer;

GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO makhmudova_operator;
GRANT INSERT, UPDATE ON orders, order_items TO makhmudova_operator;

GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA service_center TO makhmudova_operator;

REVOKE ALL ON ALL TABLES IN SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA service_center FROM PUBLIC;
