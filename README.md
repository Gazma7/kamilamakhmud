# Goyda
# УП 11.01 — База данных сервисного центра

Учебная практика УП 11.01 «Разработка, администрирование и защита баз данных».
Студент: **Махмудова** (группа **ИС 24/9-2В**).
Период: 08.12–14.12.2026.

## Предметная область

База данных ведёт учёт заказов на ремонт техники в сервисном центре:

- клиенты и принадлежащие им устройства (у клиента может быть несколько устройств);
- заказы на ремонт: каждый заказ относится к одному устройству, по устройству может быть несколько заказов в разные даты; у заказа есть дата приёма, плановая дата завершения (если известна), фактическая дата завершения, статус и ответственный сотрудник;
- каталог услуг с текущей ценой;
- позиции заказа — связь «многие ко многим» между заказами и услугами с количеством и ценой на момент оформления.

Статусы заказа: `принят`, `выполняется`, `завершён`, `отменён`.
Завершённый заказ обязан иметь фактическую дату завершения, остальные — нет (ограничение `chk_orders_completed`).

| Параметр | Значение |
|---|---|
| СУБД | PostgreSQL 16 (все скрипты проверены на 16.15) |
| База данных | `service_center_Makhmudova` (кодировка UTF8) |
| Схема | `service_center` |
| Таблицы | `clients`, `devices`, `employees`, `services`, `orders`, `order_items` |
| Связи | 1:N clients→devices, devices→orders, employees→orders; M:N orders↔services через order_items |
| Нормализация | 3НФ |
| Клиент | psql; pgAdmin/DBeaver — для просмотра |

## Структура репозитория
UP_11_01_Makhmudova/
├── README.md
├── design/
│ ├── erd.pdf — ER-диаграмма
│ └── data_dictionary.md — словарь данных
├── sql/
│ ├── 01_create_database.sql — CREATE DATABASE
│ ├── 02_schema.sql — схема, таблицы, ключи, ограничения
│ ├── 03_seed.sql — основной демонстрационный набор
│ ├── 04_queries.sql — запросы Q01–Q10
│ ├── 05_dml_transactions.sql — транзакции D01–D04
│ ├── 06_benchmark_data.sql — нагрузочный набор (10 050 заказов)
│ ├── 07_indexes.sql — индексы I01–I03
│ └── 08_roles.sql — роли оператора и наблюдателя, права
├── tests/
│ ├── 01_constraints_check.sql — A03, A04, A07: нарушения ограничений
│ ├── 02_roles_check.sql — A10, A11: проверка прав
│ ├── 03_restore_check.sql — A12: сверка базы
│ └── explain_queries.sql — A09: EXPLAIN (ANALYZE, BUFFERS)
├── evidence/
│ ├── acceptance.md
│ ├── plans_before.txt
│ ├── plans_after.txt
│ ├── deploy_log.txt
│ ├── queries_output.txt
│ ├── dml_transactions_output.txt
│ ├── constraints_check.txt
│ ├── roles_check.txt
│ └── restore_check.txt
├── backup/
│ └── database.dump
└── report/
└── (PDF отчета и сканы)

text

## Требуемые полномочия

Все скрипты выполняются ролью-владельцем (не суперпользователем), у которой есть атрибуты `CREATEDB` (для 01) и `CREATEROLE` (для 08). На общем учебном сервере такую роль и полномочия предоставляет преподаватель. Скрипты не удаляют существующие базы и роли; проверка воспроизводимости выполняется на новой пустой базе.

Параметры подключения (без секретов): хост `localhost`, порт `5432`, пользователь — ваша роль-владелец. Пароль вводится интерактивно или берётся из личного файла `pgpass.conf` / `~/.pgpass`, в репозиторий не попадает.

## Порядок развёртывания

```bash
# 1. База данных — в служебной базе postgres, вне транзакции
psql -h localhost -U postgres -d postgres -v ON_ERROR_STOP=1 -f sql/01_create_database.sql

# 2. Схема, таблицы, ограничения
psql -h localhost -U postgres -d service_center_Makhmudova -v ON_ERROR_STOP=1 -f sql/02_schema.sql

# 3. Основной набор данных
psql -h localhost -U postgres -d service_center_Makhmudova -v ON_ERROR_STOP=1 -f sql/03_seed.sql
Запросы и транзакции
bash
psql -h localhost -U postgres -d service_center_Makhmudova -e -f sql/04_queries.sql
psql -h localhost -U postgres -d service_center_Makhmudova -e -f sql/05_dml_transactions.sql
psql -h localhost -U postgres -d service_center_Makhmudova -e -f tests/01_constraints_check.sql
Нагрузочные данные, индексы и замеры
bash
psql -h localhost -U postgres -d service_center_Makhmudova -v ON_ERROR_STOP=1 -f sql/06_benchmark_data.sql
psql -h localhost -U postgres -d service_center_Makhmudova -f tests/explain_queries.sql > evidence/plans_before.txt
psql -h localhost -U postgres -d service_center_Makhmudova -v ON_ERROR_STOP=1 -f sql/07_indexes.sql
psql -h localhost -U postgres -d service_center_Makhmudova -f tests/explain_queries.sql > evidence/plans_after.txt
Индекс	Поля	Назначение	Запрос
I01 idx_order_items_order_id	order_items(order_id)	внешний ключ, соединение заказов и позиций	Q05, Q07, Q10, план №2
I02 idx_orders_accepted_date	orders(accepted_date)	поиск заказов за период	Q10, план №2
I03 idx_orders_status_accepted_date	orders(status, accepted_date)	активные заказы за период с сортировкой по дате	Q01 (план №1), Q08
Роли и права
bash
psql -h localhost -U postgres -d service_center_Makhmudova -v ON_ERROR_STOP=1 -f sql/08_roles.sql
Роль	Права
владелец	владеет объектами, DDL, управление правами, резервное копирование
makhmudova_operator (LOGIN)	CONNECT, USAGE схемы, SELECT всех таблиц, INSERT/UPDATE orders и order_items, USAGE последовательностей; без DELETE, DDL, изменения справочников
makhmudova_observer (LOGIN)	CONNECT, USAGE схемы, SELECT всех таблиц; без изменений
Обе роли: NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS NOINHERIT, не владеют объектами. Права PUBLIC сняты.

Назначение паролей (интерактивно, не в SQL-файлах):

bash
psql -h localhost -U postgres -d service_center_Makhmudova
\password makhmudova_operator
\password makhmudova_observer
Проверка прав:

bash
psql -h localhost -U makhmudova_operator -d service_center_Makhmudova -e -f tests/02_roles_check.sql
psql -h localhost -U makhmudova_observer -d service_center_Makhmudova -e -f tests/02_roles_check.sql
Резервное копирование и восстановление
bash
pg_dump -h localhost -U postgres -d service_center_Makhmudova -Fc -f backup/database.dump

psql -h localhost -U postgres -d postgres -c "CREATE DATABASE service_center_Makhmudova_restore WITH TEMPLATE = template0 ENCODING = 'UTF8'"
pg_restore -h localhost -U postgres -d service_center_Makhmudova_restore --exit-on-error backup/database.dump

psql -h localhost -U postgres -d service_center_Makhmudova         -f tests/03_restore_check.sql > orig.txt
psql -h localhost -U postgres -d service_center_Makhmudova_restore -f tests/03_restore_check.sql > restored.txt
diff orig.txt restored.txt
При восстановлении на другом экземпляре, где ролей ещё нет:

bash
pg_restore -h <хост> -U postgres -d <новая_база> --no-owner --no-privileges backup/database.dump
# затем sql/08_roles.sql (при другом имени базы — заменить в REVOKE/GRANT ... ON DATABASE)
Результаты
Все критерии A01–A12 пройдены, техническая часть A13 подтверждена полным прогоном на чистой базе — см. evidence/acceptance.md.

text

**Что делать?**
1. Скопируйте этот текст.
2. Вставьте его в ваш `README.md` на GitHub.
3. Нажмите **Commit changes**.

Если вы хотите указать в самом верху не только фамилию, но и имя с отчеством (например, *Махмудова Камила ...*), просто впишите их в 4-й строке. Готово!
