-- ==============================================================================
-- УП 11.01 — Скрипт №4: Аналитические запросы Q01–Q10
-- Студент: Мамедова Зарина
-- 
-- Описание:
-- Набор SQL-запросов для извлечения бизнес-аналитики. 
-- Показывают навыки работы с JOIN, GROUP BY, агрегатными функциями, 
-- подзапросами и фильтрацией.
-- ==============================================================================

SET search_path TO service_center, public;

-- Q01: Список клиентов и подсчет количества их устройств.
-- Бизнес-смысл: понять, у кого больше техники (VIP-клиенты).
-- Используется LEFT JOIN, чтобы показать клиентов даже без устройств.
SELECT c.id, c.full_name, COUNT(d.id) AS devices_count FROM clients c LEFT JOIN devices d ON d.client_id = c.id GROUP BY c.id, c.full_name ORDER BY devices_count DESC;

-- Q02: Полная карточка заказов.
-- Бизнес-смысл: диспетчер видит, кто сдал устройство и кто ремонтирует.
SELECT o.id, c.full_name AS client, d.brand AS device, e.full_name AS employee, o.status FROM orders o JOIN devices d ON d.id = o.device_id JOIN clients c ON c.id = d.client_id JOIN employees e ON e.id = o.employee_id ORDER BY o.id;

-- Q03: Финансовая стоимость каждого заказа.
-- Бизнес-смысл: рассчитать чек по каждому заказу (умножение количества на цену).
SELECT o.id, SUM(os.quantity * os.price_at_order) AS total_amount FROM orders o JOIN order_services os ON os.order_id = o.id GROUP BY o.id ORDER BY total_amount DESC;

-- Q04: Активные заказы (в работе или приняты).
-- Бизнес-смысл: отчет для мастера, что нужно делать прямо сейчас.
SELECT o.id, d.serial, o.status, o.order_date FROM orders o JOIN devices d ON d.id = o.device_id WHERE o.status IN ('accepted', 'in_progress');

-- Q05: Выручка и популярность услуг.
-- Бизнес-смысл: какая услуга приносит больше всего денег.
SELECT s.name, SUM(os.quantity) AS total_qty, SUM(os.quantity * os.price_at_order) AS total_revenue FROM services s JOIN order_services os ON os.service_id = s.id GROUP BY s.id, s.name ORDER BY total_revenue DESC;

-- Q06: Загруженность сотрудников.
-- Бизнес-смысл: расчет KPI сотрудников (сколько заказов закрыли).
SELECT e.full_name, e.role, COUNT(o.id) AS orders_count FROM employees e LEFT JOIN orders o ON o.employee_id = e.id GROUP BY e.id, e.full_name, e.role ORDER BY orders_count DESC;

-- Q07: Клиенты с устройствами Apple.
-- Бизнес-смысл: маркетинговая выборка для отправки спецпредложений владельцам Apple.
SELECT c.full_name, c.phone, d.model FROM clients c JOIN devices d ON d.client_id = c.id WHERE d.brand = 'Apple';

-- Q08: Средний чек по завершенным заказам (подзапрос).
-- Бизнес-смысл: финансовая аналитика для директора.
SELECT ROUND(AVG(total), 2) AS avg_check FROM (SELECT o.id, SUM(os.quantity * os.price_at_order) AS total FROM orders o JOIN order_services os ON os.order_id = o.id WHERE o.status = 'completed' GROUP BY o.id) sub;

-- Q09: Услуги, которые ни разу не заказывали.
-- Бизнес-смысл: поиск "мертвых" позиций в прайсе (возможно, их нужно убрать или уценить).
SELECT s.id, s.name FROM services s LEFT JOIN order_services os ON os.service_id = s.id WHERE os.id IS NULL;

-- Q10: Просроченные заказы.
-- Бизнес-смысл: поиск проблем (планируемая дата прошла, а заказ не готов). 
SELECT o.id, d.serial, o.planned_end_date, o.status FROM orders o JOIN devices d ON d.id = o.device_id WHERE o.status IN ('accepted', 'in_progress') AND o.planned_end_date < CURRENT_DATE;