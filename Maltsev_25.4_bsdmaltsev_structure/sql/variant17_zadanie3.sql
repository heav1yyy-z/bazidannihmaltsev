-- Вариант 17 (Пиццерия с доставкой). Задание 3: триггер, VIEW для курьера, отчёт
-- Автор: Мальцев Владимир Владимирович, группа 25/4, PostgreSQL 16

CREATE TABLE IF NOT EXISTS bonus_audit_log (
    log_id BIGSERIAL PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(order_id),
    customer_id BIGINT NOT NULL REFERENCES customers(customer_id),
    delivery_minutes NUMERIC(10, 2) NOT NULL,
    bonus_added INT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION fn_bonus_on_late_delivery()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_minutes NUMERIC(10, 2);
    v_customer_id BIGINT;
    v_bonus INT;
BEGIN
    IF NEW.delivered_at IS NOT NULL
       AND (OLD.delivered_at IS NULL OR NEW.delivered_at <> OLD.delivered_at) THEN

        v_minutes := EXTRACT(EPOCH FROM (NEW.delivered_at - NEW.dispatched_at)) / 60.0;

        IF v_minutes > 60 THEN
            v_bonus := 100;

            SELECT customer_id INTO v_customer_id
            FROM orders
            WHERE order_id = NEW.order_id;

            UPDATE customers
            SET bonus_points = bonus_points + v_bonus
            WHERE customer_id = v_customer_id;

            UPDATE orders
            SET bonus_accrued = bonus_accrued + v_bonus
            WHERE order_id = NEW.order_id;

            INSERT INTO bonus_audit_log (order_id, customer_id, delivery_minutes, bonus_added)
            VALUES (NEW.order_id, v_customer_id, ROUND(v_minutes, 2), v_bonus);
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_bonus_on_late_delivery ON deliveries;
CREATE TRIGGER trg_bonus_on_late_delivery
AFTER INSERT OR UPDATE OF delivered_at ON deliveries
FOR EACH ROW
EXECUTE FUNCTION fn_bonus_on_late_delivery();

CREATE OR REPLACE VIEW v_courier_delivery_tasks AS
SELECT
    d.delivery_id,
    d.order_id,
    d.courier_id,
    c.full_name AS courier_name,
    a.district,
    a.street,
    a.house,
    a.apartment,
    a.intercom_code,
    cust.full_name AS customer_name,
    cust.phone AS customer_phone,
    d.dispatched_at,
    d.delivered_at,
    d.delivery_status
FROM deliveries d
JOIN couriers c ON c.courier_id = d.courier_id
JOIN orders o ON o.order_id = d.order_id
JOIN addresses a ON a.address_id = o.address_id
JOIN customers cust ON cust.customer_id = o.customer_id;

CREATE OR REPLACE VIEW v_avg_delivery_time_by_courier_district AS
SELECT
    c.courier_id,
    c.full_name AS courier_name,
    a.district,
    COUNT(d.delivery_id) AS completed_deliveries,
    ROUND(AVG(EXTRACT(EPOCH FROM (d.delivered_at - d.dispatched_at)) / 60.0), 2) AS avg_delivery_minutes
FROM deliveries d
JOIN couriers c ON c.courier_id = d.courier_id
JOIN orders o ON o.order_id = d.order_id
JOIN addresses a ON a.address_id = o.address_id
WHERE d.delivered_at IS NOT NULL
GROUP BY c.courier_id, c.full_name, a.district
ORDER BY a.district, avg_delivery_minutes;
