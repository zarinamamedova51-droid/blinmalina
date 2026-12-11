# Словарь данных (Data Dictionary)

## Таблица `clients` (Клиенты)
*Хранит персональные данные заказчиков.*

| Поле | Тип | Ограничения | Описание |
|---|---|---|---|
| `id` | SERIAL | PRIMARY KEY | Уникальный идентификатор |
| `full_name` | VARCHAR(200) | NOT NULL | ФИО клиента |
| `phone` | VARCHAR(32) | UNIQUE, NOT NULL | Контактный телефон |
| `email` | VARCHAR(200) | — | Электронная почта |
| `created_at` | TIMESTAMP | DEFAULT now() | Дата регистрации в системе |

## Таблица `devices` (Устройства)
*Реестр техники, сданной клиентами.*

| Поле | Тип | Ограничения | Описание |
|---|---|---|---|
| `id` | SERIAL | PRIMARY KEY | Уникальный идентификатор |
| `client_id` | INT | FK → clients.id, RESTRICT | Владелец устройства |
| `type` | VARCHAR(80) | NOT NULL | Тип (Смартфон, Ноутбук и т.д.) |
| `brand` | VARCHAR(80) | — | Производитель |
| `model` | VARCHAR(80) | — | Модель |
| `serial` | VARCHAR(80) | UNIQUE, NOT NULL | Серийный номер |

## Таблица `employees` (Сотрудники)
*Справочник персонала сервисного центра.*

| Поле | Тип | Ограничения | Описание |
|---|---|---|---|
| `id` | SERIAL | PRIMARY KEY | Уникальный идентификатор |
| `full_name` | VARCHAR(200) | NOT NULL | ФИО сотрудника |
| `role` | VARCHAR(80) | NOT NULL | Должность (Техник, Мастер) |

## Таблица `services` (Услуги)
*Прайс-лист сервисного центра.*

| Поле | Тип | Ограничения | Описание |
|---|---|---|---|
| `id` | SERIAL | PRIMARY KEY | Уникальный идентификатор |
| `name` | VARCHAR(200) | NOT NULL | Название услуги |
| `current_price` | DECIMAL(10,2)| NOT NULL, CHECK >= 0 | Актуальная цена |

## Таблица `orders` (Заказы)
*Центральная таблица, связывающая устройства, сотрудников и статусы.*

| Поле | Тип | Ограничения | Описание |
|---|---|---|---|
| `id` | SERIAL | PRIMARY KEY | Уникальный идентификатор |
| `device_id` | INT | FK → devices.id, RESTRICT | Устройство в ремонте |
| `employee_id` | INT | FK → employees.id, RESTRICT | Ответственный сотрудник |
| `order_date` | DATE | NOT NULL | Дата приема |
| `planned_end_date` | DATE | — | Планируемая дата завершения |
| `actual_end_date` | DATE | — | Фактическая дата завершения |
| `status` | VARCHAR(20) | CHECK IN (...) | Статус заказа |
| `created_at` | TIMESTAMP | DEFAULT now() | Время создания записи |

## Таблица `order_services` (Позиции заказа)
*Детализация заказа (какие услуги были оказаны).*

| Поле | Тип | Ограничения | Описание |
|---|---|---|---|
| `id` | SERIAL | PRIMARY KEY | Уникальный идентификатор |
| `order_id` | INT | FK → orders.id, CASCADE | Ссылка на заказ |
| `service_id` | INT | FK → services.id, RESTRICT | Ссылка на услугу |
| `quantity` | SMALLINT | NOT NULL, CHECK > 0 | Количество |
| `price_at_order` | DECIMAL(10,2)| NOT NULL, CHECK >= 0 | Цена на момент оформления |