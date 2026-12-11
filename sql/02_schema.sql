CREATE SCHEMA IF NOT EXISTS service_center;
SET search_path TO service_center, public;

CREATE TABLE clients (
    client_id     integer      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name     varchar(120) NOT NULL,
    phone         varchar(20)  NOT NULL,
    email         varchar(120),
    created_at    timestamptz  NOT NULL DEFAULT now(),
    CONSTRAINT uq_clients_phone UNIQUE (phone),
    CONSTRAINT chk_clients_phone CHECK (phone ~ '^\+?[0-9\- ]{7,20}$')
);

CREATE TABLE devices (
    device_id     integer      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    client_id     integer      NOT NULL REFERENCES clients(client_id)
                                   ON UPDATE CASCADE ON DELETE RESTRICT,
    kind          varchar(60)  NOT NULL,
    model         varchar(120) NOT NULL,
    serial_no     varchar(80)  NOT NULL,
    CONSTRAINT uq_devices_serial UNIQUE (serial_no)
);

CREATE TABLE employees (
    employee_id   integer      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name     varchar(120) NOT NULL,
    position      varchar(80)  NOT NULL,
    hired_on      date         NOT NULL DEFAULT current_date,
    CONSTRAINT chk_employees_hired CHECK (hired_on <= current_date)
);

CREATE TABLE services (
    service_id    integer        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name          varchar(120)   NOT NULL,
    price         numeric(12,2)  NOT NULL,
    is_active     boolean        NOT NULL DEFAULT true,
    CONSTRAINT uq_services_name UNIQUE (name),
    CONSTRAINT chk_services_price CHECK (price >= 0)
);

CREATE TABLE orders (
    order_id         integer      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    device_id        integer      NOT NULL REFERENCES devices(device_id)
                                     ON UPDATE CASCADE ON DELETE RESTRICT,
    employee_id      integer      NOT NULL REFERENCES employees(employee_id)
                                     ON UPDATE CASCADE ON DELETE RESTRICT,
    accepted_date    date         NOT NULL DEFAULT current_date,
    planned_date     date,
    completed_date   date,
    status           varchar(15)  NOT NULL DEFAULT 'принят',
    CONSTRAINT chk_orders_status CHECK (status IN ('принят','выполняется','завершён','отменён')),
    CONSTRAINT chk_orders_planned CHECK (planned_date IS NULL OR planned_date >= accepted_date),
    CONSTRAINT chk_orders_completed CHECK (
        (status = 'завершён' AND completed_date IS NOT NULL)
        OR (status <> 'завершён' AND completed_date IS NULL)
    ),
    CONSTRAINT chk_orders_completed_date CHECK (
        completed_date IS NULL OR completed_date >= accepted_date
    )
);

CREATE TABLE order_items (
    order_id      integer       NOT NULL REFERENCES orders(order_id)
                                    ON UPDATE CASCADE ON DELETE CASCADE,
    service_id    integer       NOT NULL REFERENCES services(service_id)
                                    ON UPDATE CASCADE ON DELETE RESTRICT,
    quantity      integer       NOT NULL,
    price_at_sale numeric(12,2) NOT NULL,
    PRIMARY KEY (order_id, service_id),
    CONSTRAINT chk_items_qty   CHECK (quantity > 0),
    CONSTRAINT chk_items_price CHECK (price_at_sale >= 0)
);

COMMENT ON TABLE clients     IS 'Клиенты сервисного центра';
COMMENT ON TABLE devices     IS 'Устройства клиентов';
COMMENT ON TABLE employees   IS 'Сотрудники сервисного центра';
COMMENT ON TABLE services    IS 'Каталог услуг';
COMMENT ON TABLE orders      IS 'Заказы на ремонт';
COMMENT ON TABLE order_items IS 'Позиции заказа (связь M:N orders↔services)';
