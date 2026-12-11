# Словарь данных

База данных: `service_center_Makhmudova`
Схема: `service_center`

## 1. Таблица `clients` (Клиенты)
Хранит информацию о клиентах сервисного центра.

| Поле | Тип данных | Ограничения | Описание |
|---|---|---|---|
| `client_id` | `integer` | PRIMARY KEY, IDENTITY | Уникальный идентификатор клиента |
| `full_name` | `varchar(120)` | NOT NULL | ФИО клиента |
| `phone` | `varchar(20)` | NOT NULL, UNIQUE, CHECK (формат телефона) | Контактный телефон |
| `email` | `varchar(120)` | | Электронная почта (может быть пустой) |
| `created_at` | `timestamptz` | NOT NULL, DEFAULT now() | Дата и время добавления клиента |

## 2. Таблица `devices` (Устройства)
Хранит устройства, принадлежащие клиентам.

| Поле | Тип данных | Ограничения | Описание |
|---|---|---|---|
| `device_id` | `integer` | PRIMARY KEY, IDENTITY | Уникальный идентификатор устройства |
| `client_id` | `integer` | NOT NULL, FOREIGN KEY (clients) | Ссылка на владельца устройства |
| `kind` | `varchar(60)` | NOT NULL | Тип устройства (ноутбук, смартфон и т.д.) |
| `model` | `varchar(120)` | NOT NULL | Модель устройства |
| `serial_no` | `varchar(80)` | NOT NULL, UNIQUE | Серийный номер устройства |

## 3. Таблица `employees` (Сотрудники)
Сотрудники сервисного центра, ответственные за заказы.

| Поле | Тип данных | Ограничения | Описание |
|---|---|---|---|
| `employee_id` | `integer` | PRIMARY KEY, IDENTITY | Уникальный идентификатор сотрудника |
| `full_name` | `varchar(120)` | NOT NULL | ФИО сотрудника |
| `position` | `varchar(80)` | NOT NULL | Должность |
| `hired_on` | `date` | NOT NULL, DEFAULT current_date, CHECK (дата <= текущей) | Дата приема на работу |

## 4. Таблица `services` (Услуги)
Каталог предоставляемых услуг с актуальными ценами.

| Поле | Тип данных | Ограничения | Описание |
|---|---|---|---|
| `service_id` | `integer` | PRIMARY KEY, IDENTITY | Уникальный идентификатор услуги |
| `name` | `varchar(120)` | NOT NULL, UNIQUE | Наименование услуги |
| `price` | `numeric(12,2)` | NOT NULL, CHECK (цена >= 0) | Текущая стоимость услуги |
| `is_active` | `boolean` | NOT NULL, DEFAULT true | Флаг активности услуги |

## 5. Таблица `orders` (Заказы)
Заказы на ремонт техники.

| Поле | Тип данных | Ограничения | Описание |
|---|---|---|---|
| `order_id` | `integer` | PRIMARY KEY, IDENTITY | Уникальный идентификатор заказа |
| `device_id` | `integer` | NOT NULL, FOREIGN KEY (devices) | Устройство, принятое в ремонт |
| `employee_id` | `integer` | NOT NULL, FOREIGN KEY (employees) | Ответственный сотрудник |
| `accepted_date` | `date` | NOT NULL, DEFAULT current_date | Дата приема заказа |
| `planned_date` | `date` | CHECK (>= accepted_date) | Плановая дата завершения |
| `completed_date` | `date` | CHECK (>= accepted_date) | Фактическая дата завершения |
| `status` | `varchar(15)` | NOT NULL, DEFAULT 'принят', CHECK (принят/выполняется/завершён/отменён) | Текущий статус заказа |

## 6. Таблица `order_items` (Позиции заказов)
Связь «многие ко многим» между заказами и услугами. Фиксирует цену на момент оформления.

| Поле | Тип данных | Ограничения | Описание |
|---|---|---|---|
| `order_id` | `integer` | PRIMARY KEY (составной), FOREIGN KEY (orders) | Ссылка на заказ |
| `service_id` | `integer` | PRIMARY KEY (составной), FOREIGN KEY (services) | Ссылка на услугу |
| `quantity` | `integer` | NOT NULL, CHECK (количество > 0) | Количество услуг в заказе |
| `price_at_sale` | `numeric(12,2)` | NOT NULL, CHECK (цена >= 0) | Стоимость услуги на момент оформления |

---
## Бизнес-правила и связи
- **Связи:**
  - `clients` (1) → (N) `devices` (Один клиент может иметь много устройств).
  - `devices` (1) → (N) `orders` (По одному устройству может быть несколько заказов).
  - `employees` (1) → (N) `orders` (Один сотрудник ведет несколько заказов).
  - `orders` (N) ↔ (M) `services` (Реализована через таблицу `order_items`).
- **Ограничения:**
  - Завершенный заказ (`status = 'завершён'`) обязан иметь заполненное поле `completed_date`. Для остальных статусов это поле должно быть `NULL` (ограничение `chk_orders_completed`).
  - Цены и количества не могут быть отрицательными.
- **Нормализация:** Структура приведена к Третьей нормальной форме (3НФ).
