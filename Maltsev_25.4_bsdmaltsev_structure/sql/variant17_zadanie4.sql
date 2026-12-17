-- Вариант 17 (Пиццерия с доставкой). Задание 4: миграция под пиковую нагрузку (5 заказов/мин)
-- Автор: Мальцев Владимир Владимирович, группа 25/4, PostgreSQL 16

ALTER TABLE orders
    ADD COLUMN kitchen_id INT NOT NULL DEFAULT 1,
    ADD COLUMN ready_at TIMESTAMPTZ,
    ADD COLUMN updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

ALTER TABLE deliveries
    ADD COLUMN planned_at TIMESTAMPTZ;

CREATE INDEX IF NOT EXISTS idx_orders_kitchen_created
    ON orders (kitchen_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_deliveries_active_courier
    ON deliveries (courier_id, delivery_status)
    WHERE delivered_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_payments_status_paid_at
    ON payments (status, paid_at DESC);
