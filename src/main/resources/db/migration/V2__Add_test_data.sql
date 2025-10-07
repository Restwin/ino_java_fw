-- ЗАПОЛНЕНИЕ ТЕСТОВЫМИ ДАННЫМИ

-- Очистка таблиц перед вставкой (на случай повторного запуска)
TRUNCATE TABLE order_item, "order", product, customer, order_status RESTART IDENTITY CASCADE;


-- 1. Заполнение справочника статусов
INSERT INTO order_status (status_name) VALUES
('Новый'),
('В обработке'),
('Ожидает оплаты'),
('Оплачен'),
('Отправлен'),
('Доставлен'),
('Отменен');


-- 2. Заполнение таблицы клиентов (20 записей)
INSERT INTO customer (first_name, last_name, email, phone) VALUES
('Иван', 'Иванов', 'ivan.ivanov@example.com', '+79001112233'),
('Петр', 'Петров', 'petr.petrov@example.com', '+79002223344'),
('Анна', 'Сидорова', 'anna.sidorova@example.com', '+79003334455'),
('Мария', 'Кузнецова', 'maria.k@example.com', '+79004445566'),
('Алексей', 'Смирнов', 'alex.smirnov@example.com', '+79005556677'),
('Елена', 'Васильева', 'elena.v@example.com', '+79006667788'),
('Дмитрий', 'Михайлов', 'dmitry.m@example.com', '+79007778899'),
('Ольга', 'Новикова', 'olga.n@example.com', '+79008889900'),
('Сергей', 'Федоров', 'sergey.f@example.com', '+79011112233'),
('Екатерина', 'Морозова', 'katya.m@example.com', '+79012223344'),
('Андрей', 'Волков', 'andrey.v@example.com', '+79013334455'),
('Татьяна', 'Алексеева', 'tatyana.a@example.com', '+79014445566'),
('Михаил', 'Лебедев', 'mikhail.l@example.com', '+79015556677'),
('Ирина', 'Семенова', 'irina.s@example.com', '+79016667788'),
('Николай', 'Егоров', 'nikolay.e@example.com', '+79017778899'),
('Светлана', 'Павлова', 'svetlana.p@example.com', '+79018889900'),
('Владимир', 'Козлов', 'vladimir.k@example.com', '+79021112233'),
('Наталья', 'Степанова', 'natalya.s@example.com', '+79022223344'),
('Юрий', 'Николаев', 'yuriy.n@example.com', '+79023334455'),
('Людмила', 'Орлова', 'lyudmila.o@example.com', '+79024445566');


-- 3. Заполнение таблицы товаров (20 записей)
INSERT INTO product (description, price, quantity, category) VALUES
('Ноутбук ProBook 15 G9', 85000.00, 50, 'Электроника'),
('Смартфон Galaxy S25', 65000.00, 120, 'Электроника'),
('Беспроводные наушники Buds 3', 7500.00, 300, 'Аксессуары'),
('Умные часы Watch GT 5', 21000.00, 80, 'Электроника'),
('Книга "Изучаем Java", 2-е издание', 2500.50, 200, 'Книги'),
('Кофемашина DeLonghi ECAM', 45000.00, 40, 'Бытовая техника'),
('Робот-пылесос RoboRock S8', 52000.00, 60, 'Бытовая техника'),
('Внешний SSD SanDisk 1TB', 8900.00, 150, 'Аксессуары'),
('Механическая клавиатура Keychron K2', 12500.00, 90, 'Аксессуары'),
('Монитор 27" 4K Dell UltraSharp', 62000.00, 35, 'Электроника'),
('Электрический чайник Bosch', 4200.00, 180, 'Бытовая техника'),
('Рюкзак для ноутбука', 3800.00, 250, 'Аксессуары'),
('Книга "Чистый код" Р. Мартин', 1800.00, 400, 'Книги'),
('Веб-камера Logitech C920', 6700.00, 110, 'Аксессуары'),
('Игровое кресло DX-Racer', 28000.00, 25, 'Мебель'),
('Стол с регулировкой высоты', 35000.00, 20, 'Мебель'),
('Увлажнитель воздуха SmartMi', 6800.00, 75, 'Бытовая техника'),
('Чехол для смартфона Galaxy S25', 1500.00, 500, 'Аксессуары'),
('Зарядное устройство GaN 65W', 2900.00, 400, 'Аксессуары'),
('Книга "Паттерны проектирования" Э. Фримен', 3100.00, 150, 'Книги');

-- 4. Заполнение таблицы заказов и их состава (20+ записей)
-- Формируем 15 заказов
-- Заказ 1 от клиента 1
INSERT INTO "order" (customer_id, order_date, status_id) VALUES (1, NOW() - interval '10 days', 6);
INSERT INTO order_item(order_id, product_id, quantity, price_per_unit) VALUES (1, 1, 1, 85000.00), (1, 9, 1, 12500.00);

-- Заказ 2 от клиента 2
INSERT INTO "order" (customer_id, order_date, status_id) VALUES (2, NOW() - interval '9 days', 6);
INSERT INTO order_item(order_id, product_id, quantity, price_per_unit) VALUES (2, 2, 1, 65000.00);

-- Заказ 3 от клиента 3
INSERT INTO "order" (customer_id, order_date, status_id) VALUES (3, NOW() - interval '8 days', 5);
INSERT INTO order_item(order_id, product_id, quantity, price_per_unit) VALUES (3, 5, 2, 2500.50), (3, 13, 1, 1800.00);

-- Заказ 4 от клиента 4
INSERT INTO "order" (customer_id, order_date, status_id) VALUES (4, NOW() - interval '7 days', 5);
INSERT INTO order_item(order_id, product_id, quantity, price_per_unit) VALUES (4, 7, 1, 52000.00);

-- Заказ 5 от клиента 1
INSERT INTO "order" (customer_id, order_date, status_id) VALUES (1, NOW() - interval '6 days', 4);
INSERT INTO order_item(order_id, product_id, quantity, price_per_unit) VALUES (5, 3, 1, 7500.00), (5, 4, 1, 21000.00);

-- Заказ 6 от клиента 5
INSERT INTO "order" (customer_id, order_date, status_id) VALUES (5, NOW() - interval '5 days', 4);
INSERT INTO order_item(order_id, product_id, quantity, price_per_unit) VALUES (6, 10, 1, 62000.00);

-- Заказ 7 от клиента 6
INSERT INTO "order" (customer_id, order_date, status_id) VALUES (6, NOW() - interval '4 days', 2);
INSERT INTO order_item(order_id, product_id, quantity, price_per_unit) VALUES (7, 6, 1, 45000.00);

-- Заказ 8 от клиента 7
INSERT INTO "order" (customer_id, order_date, status_id) VALUES (7, NOW() - interval '4 days', 2);
INSERT INTO order_item(order_id, product_id, quantity, price_per_unit) VALUES (8, 12, 3, 3800.00);

-- Заказ 9 от клиента 8
INSERT INTO "order" (customer_id, order_date, status_id) VALUES (8, NOW() - interval '3 days', 2);
INSERT INTO order_item(order_id, product_id, quantity, price_per_unit) VALUES (9, 14, 1, 6700.00), (9, 19, 2, 2900.00);

-- Заказ 10 от клиента 9
INSERT INTO "order" (customer_id, order_date, status_id) VALUES (9, NOW() - interval '2 days', 1);
INSERT INTO order_item(order_id, product_id, quantity, price_per_unit) VALUES (10, 15, 1, 28000.00);

-- Заказ 11 от клиента 10
INSERT INTO "order" (customer_id, order_date, status_id) VALUES (10, NOW() - interval '2 days', 1);
INSERT INTO order_item(order_id, product_id, quantity, price_per_unit) VALUES (11, 20, 1, 3100.00);

-- Заказ 12 от клиента 11
INSERT INTO "order" (customer_id, order_date, status_id) VALUES (11, NOW() - interval '1 day', 1);
INSERT INTO order_item(order_id, product_id, quantity, price_per_unit) VALUES (12, 1, 1, 85000.00);

-- Заказ 13 от клиента 2
INSERT INTO "order" (customer_id, order_date, status_id) VALUES (2, NOW() - interval '1 day', 1);
INSERT INTO order_item(order_id, product_id, quantity, price_per_unit) VALUES (13, 2, 1, 65000.00), (13, 18, 1, 1500.00);

-- Заказ 14 от клиента 15
INSERT INTO "order" (customer_id, order_date, status_id) VALUES (15, NOW(), 1);
INSERT INTO order_item(order_id, product_id, quantity, price_per_unit) VALUES (14, 8, 2, 8900.00);

-- Заказ 15 от клиента 18
INSERT INTO "order" (customer_id, order_date, status_id) VALUES (18, NOW(), 1);
INSERT INTO order_item(order_id, product_id, quantity, price_per_unit) VALUES (15, 11, 1, 4200.00);