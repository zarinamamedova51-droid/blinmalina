# УП 11.01 — База данных сервисного центра

Учебная практика УП 11.01 «Разработка, администрирование и защита баз данных».
Студент: **Мамедова Зарина**.
СУБД: **PostgreSQL 16** (проверено на 16.15).
База данных: `service_center` (UTF8).
Схема: `service_center`.

## 1. Предметная область

База данных предназначена для автоматизации учёта заказов в сервисном центре по ремонту цифровой техники. Система позволяет вести реестр клиентов, отслеживать их устройства, назначать ответственных сотрудников, формировать перечень услуг и контролировать статусы выполнения заказов.

**Основные бизнес-процессы:**
1. Регистрация клиента и приём его устройства в ремонт.
2. Назначение ответственного сотрудника (техника или мастера).
3. Формирование сметы заказа (добавление необходимых услуг).
4. Отслеживание статуса заказа (`accepted`, `in_progress`, `completed`, `cancelled`).
5. Фиксация фактических дат завершения ремонта.

## 2. Параметры проекта

| Параметр | Значение |
|---|---|
| СУБД | PostgreSQL 16 |
| База данных | `service_center` (UTF8) |
| Схема | `service_center` |
| Таблицы | `clients`, `devices`, `employees`, `services`, `orders`, `order_services` |
| Связи | 1:N `clients→devices`, `devices→orders`, `employees→orders`; M:N `orders↔services` |
| Нормализация | 3НФ (Третья нормальная форма) |

## 3. Структура репозитория

```text
blinmalina/
├── README.md                        # Этот файл
├── design/
│   ├── data_dictionary.md           # Словарь данных
│   └── er_diagram.png               # ER-диаграмма
├── sql/
│   ├── 01_create_database.sql       # Создание базы данных
│   ├── 02_schema.sql                # Схема, таблицы, ключи
│   ├── 03_seed.sql                  # Демонстрационный набор (20/30/5/10/50/100)
│   ├── 04_queries.sql               # Запросы Q01–Q10
│   ├── 05_dml_transactions.sql      # Транзакции D01–D04
│   ├── 06_benchmark_data.sql        # Нагрузочный набор (10 000 заказов)
│   ├── 07_indexes.sql               # Индексы
│   └── 08_roles.sql                 # Роли и права
├── tests/
│   ├── 01_constraints_check.sql     # Негативные тесты ограничений
│   ├── 02_roles_check.sql           # Проверка прав
│   ├── 03_restore_check.sql         # Сверка восстановления
│   └── explain_queries.sql          # EXPLAIN (ANALYZE, BUFFERS)
├── evidence/
│   ├── acceptance.md
│   ├── deploy_log.txt
│   ├── constraints_check.txt
│   ├── queries_output.txt
│   ├── dml_transactions_output.txt
│   ├── roles_check.txt
│   ├── benchmark_results.txt
│   ├── plans_before.txt
│   ├── plans_after.txt
│   └── restore_check.txt
└── backup/
    └── database.sql