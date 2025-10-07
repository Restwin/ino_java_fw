-- СОЗДАНИЕ ТАБЛИЦ
-- Создание таблицы-справочника для статусов заказов
CREATE TABLE IF NOT EXISTS order_status (
    id SERIAL PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL UNIQUE
);

COMMENT ON TABLE order_status IS 'Справочник статусов заказов';
COMMENT ON COLUMN order_status.id IS 'Уникальный идентификатор статуса';
COMMENT ON COLUMN order_status.status_name IS 'Наименование статуса';

-- Создание таблицы для клиентов (покупателей)
CREATE TABLE IF NOT EXISTS customer (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE
);

COMMENT ON TABLE customer IS 'Таблица для хранения информации о клиентах';
COMMENT ON COLUMN customer.id IS 'Уникальный идентификатор клиента';
COMMENT ON COLUMN customer.first_name IS 'Имя клиента';
COMMENT ON COLUMN customer.last_name IS 'Фамилия клиента';
COMMENT ON COLUMN customer.phone IS 'Контактный телефон клиента';
COMMENT ON COLUMN customer.email IS 'Электронная почта клиента';

-- Создание таблицы для товаров
CREATE TABLE IF NOT EXISTS product (
    id SERIAL PRIMARY KEY,
    description TEXT NOT NULL,
    price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
    quantity INT NOT NULL CHECK (quantity >= 0),
    category VARCHAR(100)
);

COMMENT ON TABLE product IS 'Таблица для хранения информации о товарах';
COMMENT ON COLUMN product.id IS 'Уникальный идентификатор товара';
COMMENT ON COLUMN product.description IS 'Описание товара';
COMMENT ON COLUMN product.price IS 'Цена товара';
COMMENT ON COLUMN product.quantity IS 'Количество товара на складе';
COMMENT ON COLUMN product.category IS 'Категория товара';

-- Создание таблицы для заказов
CREATE TABLE IF NOT EXISTS "order" (
    id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    status_id INT NOT NULL DEFAULT 1,

    CONSTRAINT fk_customer
        FOREIGN KEY(customer_id)
        REFERENCES customer(id)
        ON DELETE CASCADE, -- Если клиент удаляется, его заказы тоже удаляются

    CONSTRAINT fk_status
        FOREIGN KEY(status_id)
        REFERENCES order_status(id)
        ON DELETE RESTRICT -- Нельзя удалить статус, если на него ссылаются заказы
);

COMMENT ON TABLE "order" IS 'Таблица заказов. Содержит общую информацию о заказе.';
COMMENT ON COLUMN "order".id IS 'Уникальный идентификатор заказа';
COMMENT ON COLUMN "order".customer_id IS 'Внешний ключ на клиента';
COMMENT ON COLUMN "order".order_date IS 'Дата и время создания заказа';
COMMENT ON COLUMN "order".status_id IS 'Внешний ключ на статус заказа';

-- Отличие от задания:
-- Создание связующей таблицы для товаров в заказе (отношение "многие-ко-многим")
-- Один заказ может содержать много товаров, и один товар может быть во многих заказах.
CREATE TABLE IF NOT EXISTS order_item (
    id SERIAL PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    price_per_unit DECIMAL(10, 2) NOT NULL CHECK (price_per_unit >= 0),

    CONSTRAINT fk_order
        FOREIGN KEY(order_id)
        REFERENCES "order"(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_product
        FOREIGN KEY(product_id)
        REFERENCES product(id)
        ON DELETE RESTRICT
);

COMMENT ON TABLE order_item IS 'Состав заказа. Связывает заказы и товары.';
COMMENT ON COLUMN order_item.order_id IS 'Внешний ключ на заказ';
COMMENT ON COLUMN order_item.product_id IS 'Внешний ключ на товар';
COMMENT ON COLUMN order_item.quantity IS 'Количество единиц товара в заказе';
COMMENT ON COLUMN order_item.price_per_unit IS 'Цена товара на момент заказа';


-- СОЗДАНИЕ ИНДЕКСОВ
-- Помимо автоматических индексов, которые PostgreSQL создает для PRIMARY KEY и UNIQUE ограничений,
-- создадим индексы для внешних ключей и полей, используемых в фильтрации, для ускорения запросов.
-- Хотя, на таких объемах они практически не будут работать, но создавать миллионы записей такое...

CREATE INDEX IF NOT EXISTS idx_order_customer_id ON "order"(customer_id);
CREATE INDEX IF NOT EXISTS idx_order_order_date ON "order"(order_date);
CREATE INDEX IF NOT EXISTS idx_order_item_order_id ON order_item(order_id);
CREATE INDEX IF NOT EXISTS idx_order_item_product_id ON order_item(product_id);