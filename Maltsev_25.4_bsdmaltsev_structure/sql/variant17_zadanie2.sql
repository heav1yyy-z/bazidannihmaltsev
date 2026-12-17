-- Вариант 17 (Пиццерия с доставкой). Задание 2: схема БД (>= 10 таблиц, PK/FK/индексы)
-- Автор: Мальцев Владимир Владимирович, группа 25/4, PostgreSQL 16

CREATE TABLE customers (
    customer_id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(30) NOT NULL UNIQUE,
    email VARCHAR(150),
    bonus_points INT NOT NULL DEFAULT 0 CHECK (bonus_points >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE addresses (
    address_id BIGSERIAL PRIMARY KEY,
    customer_id BIGINT NOT NULL REFERENCES customers(customer_id),
    district VARCHAR(100) NOT NULL,
    street VARCHAR(150) NOT NULL,
    house VARCHAR(30) NOT NULL,
    apartment VARCHAR(30),
    intercom_code VARCHAR(30)
);
CREATE INDEX idx_addresses_customer ON addresses(customer_id);
CREATE INDEX idx_addresses_district ON addresses(district);

CREATE TABLE pizzas (
    pizza_id BIGSERIAL PRIMARY KEY,
    title VARCHAR(120) NOT NULL UNIQUE,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE pizza_sizes (
    size_id SMALLSERIAL PRIMARY KEY,
    name VARCHAR(40) NOT NULL UNIQUE,
    diameter_cm SMALLINT NOT NULL CHECK (diameter_cm > 0)
);

CREATE TABLE pizza_variants (
    variant_id BIGSERIAL PRIMARY KEY,
    pizza_id BIGINT NOT NULL REFERENCES pizzas(pizza_id),
    size_id SMALLINT NOT NULL REFERENCES pizza_sizes(size_id),
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    UNIQUE (pizza_id, size_id)
);
CREATE INDEX idx_pizza_variants_pizza ON pizza_variants(pizza_id);

CREATE TABLE toppings (
    topping_id BIGSERIAL PRIMARY KEY,
    title VARCHAR(100) NOT NULL UNIQUE,
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE ingredients (
    ingredient_id BIGSERIAL PRIMARY KEY,
    title VARCHAR(120) NOT NULL UNIQUE,
    unit VARCHAR(20) NOT NULL,
    stock_qty NUMERIC(12, 3) NOT NULL DEFAULT 0 CHECK (stock_qty >= 0),
    min_stock_qty NUMERIC(12, 3) NOT NULL DEFAULT 0 CHECK (min_stock_qty >= 0)
);

CREATE TABLE recipes (
    recipe_id BIGSERIAL PRIMARY KEY,
    variant_id BIGINT NOT NULL REFERENCES pizza_variants(variant_id),
    ingredient_id BIGINT NOT NULL REFERENCES ingredients(ingredient_id),
    amount_needed NUMERIC(12, 3) NOT NULL CHECK (amount_needed > 0),
    UNIQUE (variant_id, ingredient_id)
);

CREATE TABLE suppliers (
    supplier_id BIGSERIAL PRIMARY KEY,
    company_name VARCHAR(180) NOT NULL,
    phone VARCHAR(30),
    contact_email VARCHAR(150)
);

CREATE TABLE ingredient_supplies (
    supply_id BIGSERIAL PRIMARY KEY,
    supplier_id BIGINT NOT NULL REFERENCES suppliers(supplier_id),
    ingredient_id BIGINT NOT NULL REFERENCES ingredients(ingredient_id),
    qty_received NUMERIC(12, 3) NOT NULL CHECK (qty_received > 0),
    supply_cost NUMERIC(12, 2) NOT NULL CHECK (supply_cost >= 0),
    supplied_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_supplies_supplier ON ingredient_supplies(supplier_id);
CREATE INDEX idx_supplies_ingredient ON ingredient_supplies(ingredient_id);

CREATE TABLE couriers (
    courier_id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(30) NOT NULL UNIQUE,
    district VARCHAR(100) NOT NULL,
    is_available BOOLEAN NOT NULL DEFAULT TRUE
);
CREATE INDEX idx_couriers_district ON couriers(district);

CREATE TABLE promo_codes (
    promo_id BIGSERIAL PRIMARY KEY,
    code VARCHAR(40) NOT NULL UNIQUE,
    discount_percent NUMERIC(5, 2) CHECK (discount_percent BETWEEN 0 AND 100),
    discount_amount NUMERIC(10, 2) CHECK (discount_amount >= 0),
    valid_from TIMESTAMPTZ NOT NULL,
    valid_to TIMESTAMPTZ NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE orders (
    order_id BIGSERIAL PRIMARY KEY,
    customer_id BIGINT NOT NULL REFERENCES customers(customer_id),
    address_id BIGINT NOT NULL REFERENCES addresses(address_id),
    promo_id BIGINT REFERENCES promo_codes(promo_id),
    status VARCHAR(30) NOT NULL DEFAULT 'NEW',
    total_amount NUMERIC(10, 2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0),
    bonus_accrued INT NOT NULL DEFAULT 0 CHECK (bonus_accrued >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_created_at ON orders(created_at);

CREATE TABLE order_items (
    order_item_id BIGSERIAL PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    variant_id BIGINT NOT NULL REFERENCES pizza_variants(variant_id),
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10, 2) NOT NULL CHECK (unit_price >= 0)
);
CREATE INDEX idx_order_items_order ON order_items(order_id);

CREATE TABLE order_item_toppings (
    order_item_id BIGINT NOT NULL REFERENCES order_items(order_item_id) ON DELETE CASCADE,
    topping_id BIGINT NOT NULL REFERENCES toppings(topping_id),
    quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    price_at_order NUMERIC(10, 2) NOT NULL CHECK (price_at_order >= 0),
    PRIMARY KEY (order_item_id, topping_id)
);

CREATE TABLE deliveries (
    delivery_id BIGSERIAL PRIMARY KEY,
    order_id BIGINT NOT NULL UNIQUE REFERENCES orders(order_id),
    courier_id BIGINT NOT NULL REFERENCES couriers(courier_id),
    dispatched_at TIMESTAMPTZ NOT NULL,
    delivered_at TIMESTAMPTZ,
    delivery_status VARCHAR(30) NOT NULL DEFAULT 'ON_THE_WAY'
);
CREATE INDEX idx_deliveries_courier ON deliveries(courier_id);
CREATE INDEX idx_deliveries_delivered_at ON deliveries(delivered_at);

CREATE TABLE payments (
    payment_id BIGSERIAL PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(order_id),
    method VARCHAR(30) NOT NULL,
    amount NUMERIC(10, 2) NOT NULL CHECK (amount >= 0),
    paid_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    status VARCHAR(20) NOT NULL DEFAULT 'PAID'
);
CREATE INDEX idx_payments_order ON payments(order_id);

CREATE TABLE reviews (
    review_id BIGSERIAL PRIMARY KEY,
    order_id BIGINT NOT NULL UNIQUE REFERENCES orders(order_id),
    customer_id BIGINT NOT NULL REFERENCES customers(customer_id),
    rating SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_reviews_customer ON reviews(customer_id);
