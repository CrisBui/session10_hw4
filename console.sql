CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(id),
    quantity INT NOT NULL
);

INSERT INTO products (name, stock) VALUES
('Sản phẩm A', 50),
('Sản phẩm B', 30);

-- 1
CREATE OR REPLACE FUNCTION update_product_stock()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'INSERT') THEN
        UPDATE products 
        SET stock = stock - NEW.quantity 
        WHERE id = NEW.product_id;
        RETURN NEW;
        
    ELSIF (TG_OP = 'UPDATE') THEN
        UPDATE products 
        SET stock = stock + OLD.quantity - NEW.quantity 
        WHERE id = NEW.product_id;
        RETURN NEW;
        
    ELSIF (TG_OP = 'DELETE') THEN
        UPDATE products 
        SET stock = stock + OLD.quantity 
        WHERE id = OLD.product_id;
        RETURN OLD;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- 2
CREATE TRIGGER trg_order_stock_sync
AFTER INSERT OR UPDATE OR DELETE ON orders
FOR EACH ROW
EXECUTE FUNCTION update_product_stock();

-- 3
-- Thêm đơn hàng mới (Trừ 5 sản phẩm A -> kho còn 45)
INSERT INTO orders (product_id, quantity) VALUES (1, 5);

-- Chỉnh sửa đơn hàng (Đổi từ 5 lên 12 -> kho giảm tiếp 7 -> còn 38)
UPDATE orders SET quantity = 12 WHERE id = 1;

-- Xóa đơn hàng (Trả lại 12 vào kho -> kho hồi về 50)
DELETE FROM orders WHERE id = 1;

SELECT * FROM products;
