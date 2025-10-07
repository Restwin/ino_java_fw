-- 5 ЗАПРОСОВ НА ЧТЕНИЕ (SELECT)

-- 1. Список всех заказов за последние 7 дней с именем покупателя и статусом заказа.
SELECT
    o.id AS order_id,
    o.order_date,
    c.first_name || ' ' || c.last_name AS customer_name,
    os.status_name
FROM "order" o
JOIN customer c ON o.customer_id = c.id
JOIN order_status os ON o.status_id = os.id
WHERE o.order_date >= NOW() - interval '7 days'
ORDER BY o.order_date DESC;


-- 2. Топ-3 самых популярных товара (по количеству проданных единиц).
SELECT
    p.id AS product_id,
    p.description,
    SUM(oi.quantity) AS total_sold
FROM order_item oi
JOIN product p ON oi.product_id = p.id
GROUP BY p.id, p.description
ORDER BY total_sold DESC
LIMIT 3;


-- 3. Клиенты, которые потратили в сумме больше 50,000.
SELECT
    c.id AS customer_id,
    c.first_name,
    c.last_name,
    SUM(oi.quantity * oi.price_per_unit) AS total_spent
FROM customer c
JOIN "order" o ON c.id = o.customer_id
JOIN order_item oi ON o.id = oi.order_id
GROUP BY c.id, c.first_name, c.last_name
HAVING SUM(oi.quantity * oi.price_per_unit) > 50000
ORDER BY total_spent DESC;


-- 4. Товары, которых нет на складе (quantity = 0).
SELECT id, description, category
FROM product
WHERE quantity = 0;


-- 5. Показать все товары в заказе №5, включая их количество и цену на момент заказа.
SELECT
    o.id AS order_id,
    p.description AS product_name,
    oi.quantity,
    oi.price_per_unit,
    (oi.quantity * oi.price_per_unit) AS total_item_price
FROM "order" o
JOIN order_item oi ON o.id = oi.order_id
JOIN product p ON oi.product_id = p.id
WHERE o.id = 5;


-- 3 ЗАПРОСА НА ИЗМЕНЕНИЕ (UPDATE)

-- 6. Обновление количества товара на складе после "покупки".
-- Допустим, кто-то купил 2 единицы товара с ID=3 ('Беспроводные наушники Buds 3').
UPDATE product
SET quantity = quantity - 2
WHERE id = 3;

SELECT * FROM product WHERE id = 3; -- для проверки


-- 7. Изменение статуса заказа с ID=10 на "Отправлен" (ID=5).
UPDATE "order"
SET status_id = 5
WHERE id = 10;

SELECT * FROM "order" WHERE id = 10; -- для проверки


-- 8. Сделать скидку 10% на все товары в категории "Книги".
UPDATE product
SET price = price * 0.90
WHERE category = 'Книги';

SELECT * FROM product WHERE category = 'Книги'; -- для проверки


-- 2 ЗАПРОСА НА УДАЛЕНИЕ (DELETE)
-- 9. Удаление клиентов, у которых нет ни одного заказа.
DELETE FROM customer
WHERE id IN (
    SELECT c.id
    FROM customer c
    LEFT JOIN "order" o ON c.id = o.customer_id
    WHERE o.id IS NULL
);

SELECT * FROM customer; -- для проверки, что все оставшиеся клиенты имеют заказы


-- 10. Удаление конкретного товара, например, с ID=17 ('Увлажнитель воздуха').
-- Если на товар есть ссылки из заказов, удаление будет заблокировано (ON DELETE RESTRICT).
-- Попробуем удалить, если не получится - будет ошибка, что правильно.
DELETE FROM product WHERE id = 17;

--  Эта команда завершится ошибкой, так как в заказах есть этот продукт
DELETE FROM product WHERE id = 1;
--  Ожидаемый результат:  Ошибка, связанная с нарушением внешнего ключа.