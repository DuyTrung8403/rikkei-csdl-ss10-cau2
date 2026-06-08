CREATE TABLE customers
(
    id           SERIAL PRIMARY KEY,
    name         VARCHAR(100),
    credit_limit NUMERIC(10, 2)
);

CREATE TABLE orders
(
    id           SERIAL PRIMARY KEY,
    customer_id  INT,
    FOREIGN KEY (customer_id) REFERENCES customers (id),
    order_amount NUMERIC(10, 2)
);

--Viết Function check_credit_limit() để kiểm tra tổng giá trị đơn hàng của khách hàng trước khi insert đơn mới. Nếu vượt hạn mức, raise exception
CREATE OR REPLACE FUNCTION check_credit_limit()
RETURNS TRIGGER AS $$
    DECLARE
        v_current_order_amount NUMERIC(10, 2);
        v_current_credit_limit NUMERIC(10, 2);
    BEGIN
        SELECT credit_limit INTO v_current_credit_limit FROM customers WHERE id = NEW.customer_id;
        SELECT COALESCE(SUM(order_amount), 0)  INTO v_current_order_amount FROM orders WHERE customer_id = NEW.customer_id;
        IF (v_current_order_amount + NEW.order_amount) > v_current_credit_limit THEN
            RAISE EXCEPTION 'Khach hang nay da vuot han muc chi tieu';
        end if;
        RETURN NEW;
    end;
    $$ LANGUAGE plpgsql;

--Tạo Trigger trg_check_credit gắn với bảng orders để gọi Function trước khi insert

CREATE OR REPLACE TRIGGER trg_check_credit BEFORE INSERT ON orders FOR EACH ROW
    EXECUTE FUNCTION check_credit_limit();
--Chèn dữ liệu mẫu vào customers
INSERT INTO customers(name, credit_limit) VALUES ('Duy Kiên', 10000);
--Thử insert các đơn hàng, bao gồm cả trường hợp vượt hạn mức
INSERT INTO orders (customer_id, order_amount) VALUES (4, 4000);

SELECT c.name, c.credit_limit, SUM(order_amount) FROM orders JOIN customers c on c.id = orders.customer_id GROUP BY c.id, c.name, c.credit_limit;

SELECT customer_id ,sum(order_amount) FROM orders GROUP BY customer_id ;



