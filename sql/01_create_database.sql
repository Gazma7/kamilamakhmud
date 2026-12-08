CREATE TABLE clients (
    client_id      SERIAL PRIMARY KEY,
    fullname       VARCHAR(200) NOT NULL,
    phone          VARCHAR(20) UNIQUE NOT NULL,
    email          VARCHAR(100) UNIQUE,
    address        TEXT
);

CREATE TABLE devices (
    device_id      SERIAL PRIMARY KEY,
    client_id      INT NOT NULL REFERENCES clients(client_id) ON DELETE RESTRICT,
    device_type    VARCHAR(100) NOT NULL,
    brand          VARCHAR(100) NOT NULL,
    model          VARCHAR(100) NOT NULL,
    serial_number  VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE employees (
    employee_id    SERIAL PRIMARY KEY,
    fullname       VARCHAR(200) NOT NULL,
    position       VARCHAR(100) NOT NULL,
    phone          VARCHAR(20),
    email          VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE orders (
    order_id           SERIAL PRIMARY KEY,
    device_id          INT NOT NULL REFERENCES devices(device_id) ON DELETE CASCADE,
    employee_id        INT NOT NULL REFERENCES employees(employee_id) ON DELETE RESTRICT,
    receive_date       DATE NOT NULL DEFAULT CURRENT_DATE,
    planned_end_date   DATE,
    actual_end_date    DATE,
    status             VARCHAR(20) NOT NULL CHECK (status IN ('принят','выполняется','завершён','отменён')),
    CONSTRAINT chk_dates_order 
        CHECK (
            (status = 'завершён' AND actual_end_date IS NOT NULL) 
            OR (status <> 'завершён' AND actual_end_date IS NULL)
        ),
    CONSTRAINT chk_planned_after_receive 
        CHECK (planned_end_date IS NULL OR planned_end_date >= receive_date),
    CONSTRAINT chk_actual_after_planned 
        CHECK (actual_end_date IS NULL OR planned_end_date IS NULL OR actual_end_date >= planned_end_date)
);
CREATE TABLE services (
    service_id     SERIAL PRIMARY KEY,
    name           VARCHAR(200) UNIQUE NOT NULL,
    current_price  DECIMAL(10,2) NOT NULL CHECK (current_price >= 0)
);

CREATE TABLE order_services (
    order_service_id SERIAL PRIMARY KEY,
    order_id         INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    service_id       INT NOT NULL REFERENCES services(service_id) ON DELETE RESTRICT,
    quantity         INT NOT NULL CHECK (quantity > 0),
    price_at_order   DECIMAL(10,2) NOT NULL CHECK (price_at_order >= 0),
    CONSTRAINT uq_order_service UNIQUE (order_id, service_id)