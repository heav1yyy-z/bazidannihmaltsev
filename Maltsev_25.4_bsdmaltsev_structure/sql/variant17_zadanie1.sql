-- Вариант 17 (Пиццерия с доставкой). Задание 1: нормализованная схема (BCNF)
-- Автор: Мальцев Владимир Владимирович, группа 25/4, PostgreSQL 16

CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(30) NOT NULL UNIQUE
);
COMMENT ON TABLE customers IS 'Клиенты пиццерии';

CREATE TABLE addresses (
    address_id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers(customer_id),
    district VARCHAR(100) NOT NULL,
    street VARCHAR(150) NOT NULL,
    house VARCHAR(30) NOT NULL,
    apartment VARCHAR(30),
    comment_text VARCHAR(255)
);
COMMENT ON TABLE addresses IS 'Адреса доставки клиентов';

CREATE TABLE couriers (
    courier_id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(30) NOT NULL UNIQUE,
    district VARCHAR(100) NOT NULL
);
COMMENT ON TABLE couriers IS 'Курьеры и их закреплённые районы';

CREATE TABLE pizzas (
    pizza_id SERIAL PRIMARY KEY,
    pizza_name VARCHAR(120) NOT NULL UNIQUE
);
COMMENT ON TABLE pizzas IS 'Базовые виды пицц';

CREATE TABLE pizza_sizes (
    size_id SERIAL PRIMARY KEY,
    size_code VARCHAR(20) NOT NULL UNIQUE,
    diameter_cm INT NOT NULL
);
COMMENT ON TABLE pizza_sizes IS 'Размеры пицц (25 см, 30 см, 35 см)';

CREATE TABLE pizza_variants (
    variant_id SERIAL PRIMARY KEY,
    pizza_id INT NOT NULL REFERENCES pizzas(pizza_id),
    size_id INT NOT NULL REFERENCES pizza_sizes(size_id),
    base_price NUMERIC(10, 2) NOT NULL CHECK (base_price >= 0),
    UNIQUE (pizza_id, size_id)
);
COMMENT ON TABLE pizza_variants IS 'Цена пиццы конкретного размера';

CREATE TABLE toppings (
    topping_id SERIAL PRIMARY KEY,
    topping_name VARCHAR(100) NOT NULL UNIQUE,
    topping_price NUMERIC(10, 2) NOT NULL CHECK (topping_price >= 0)
);
COMMENT ON TABLE toppings IS 'Дополнительные добавки к пицце';

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers(customer_id),
    address_id INT NOT NULL REFERENCES addresses(address_id),
    courier_id INT REFERENCES couriers(courier_id),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    delivered_at TIMESTAMP
);
COMMENT ON TABLE orders IS 'Заказы на доставку пиццы';

CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    variant_id INT NOT NULL REFERENCES pizza_variants(variant_id),
    quantity INT NOT NULL CHECK (quantity > 0),
    item_price NUMERIC(10, 2) NOT NULL CHECK (item_price >= 0)
);
COMMENT ON TABLE order_items IS 'Позиции заказа';

CREATE TABLE order_item_toppings (
    order_item_id INT NOT NULL REFERENCES order_items(order_item_id) ON DELETE CASCADE,
    topping_id INT NOT NULL REFERENCES toppings(topping_id),
    quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    PRIMARY KEY (order_item_id, topping_id)
);
COMMENT ON TABLE order_item_toppings IS 'Добавки к позициям заказа';
