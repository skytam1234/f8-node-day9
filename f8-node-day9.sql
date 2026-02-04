use ecommerce_practice;
SELECT * FROM order_items; 

SELECT * from products;

SELECT * FROM orders;

SELECT * FROM users;

SELECT * FROM comments;

-- Bài 1
ALTER TABLE order_items ADD price DECIMAL;

UPDATE order_items JOIN products ON order_items.product_id= products.id set order_items.price= (products.current_price );

SELECT SUM(price*quantity) Total FROM order_items;

-- Bài 2
SELECT u.id, u.username, SUM(oi.price*oi.quantity) as total_amount FROM orders o JOIN users u ON o.user_id=u.id JOIN order_items oi on oi.order_id=o.id WHERE MONTH(o.order_date)=1 and YEAR(o.order_date)=2026 and o.STATUS='completed' GROUP BY(o.user_id) ORDER BY total_amount desc LIMIT 5;

-- Bài 3
SELECT u.id,u.username, COUNT(c.user_id) as count_comment FROM users u JOIN comments c on u.id=c.user_id WHERE MONTH(c.created_at)=1 and YEAR(c.created_at)=2026 GROUP BY c.user_id ORDER BY count_comment desc LIMIT 5
-- Bài 4
SELECT p.id, p.name, COUNT(c.id) count_comment FROM products p LEFT JOIN comments c on p.id=c.product_id  GROUP BY p.id ORDER BY count_comment DESC
-- Bài 5
SELECT u.id, u.username, SUM(oi.price*oi.quantity) as total_amount  FROM orders o 
JOIN users u ON o.user_id=u.id JOIN order_items oi on oi.order_id=o.id 
WHERE MONTH(o.order_date)=1 and YEAR(o.order_date)=2026 and o.STATUS='completed' 
GROUP BY(o.user_id) 
HAVING total_amount>(SELECT AVG(oi.price*oi.quantity) avg from orders o JOIN order_items oi on o.id=oi.order_id 
WHERE MONTH(o.order_date)=1 and YEAR(o.order_date)=2026 and o.STATUS='completed') ;
-- Bai 6
SELECT * FROM (
                SELECT oi.product_id,p.name,SUM(oi.quantity) as total,p.category , 
                RANK() OVER (PARTITION BY p.category ORDER BY SUM(oi.quantity) DESC) AS rnk
                from order_items oi JOIN products p ON p.id= oi.product_id GROUP BY oi.product_id,p.category,p.name) K 
WHERE rnk =1

-- Bai 7

SELECT 
    u.full_name AS `Tên khách hàng`,
    IFNULL(ord.total_orders, 0) AS `Tổng số đơn hàng`,
    IFNULL(ord.total_spent, 0) AS `Tổng số tiền đã chi`,
    IFNULL(cmt.total_comments, 0) AS `Số lượng bình luận`,
    CASE 
        WHEN IFNULL(ord.total_orders, 0) > 0 
        THEN ord.total_spent / ord.total_orders 
        ELSE 0 
    END AS `Đơn hàng trung bình`
FROM users u
LEFT JOIN (
    SELECT 
        o.user_id,
        COUNT(DISTINCT o.id) AS total_orders,
        SUM(oi.quantity * oi.price) AS total_spent
    FROM orders o
    JOIN order_items oi ON o.id = oi.order_id
    WHERE o.order_date >= '2026-01-01 00:00:00' 
      AND o.order_date <= '2026-01-31 23:59:59'
    GROUP BY o.user_id
) ord ON u.id = ord.user_id
LEFT JOIN (
    SELECT 
        user_id,
        COUNT(id) AS total_comments
    FROM comments
    WHERE created_at >= '2026-01-01 00:00:00' 
      AND created_at <= '2026-01-31 23:59:59'
    GROUP BY user_id
) cmt ON u.id = cmt.user_id
WHERE ord.total_spent > 0 OR cmt.total_comments > 0
ORDER BY `Tổng số tiền đã chi` DESC;
-- bai 8
SELECT products.id , products.name , products.current_price, products.category  FROM products 
LEFT JOIN order_items ON products.id= order_items.product_id WHERE order_items.id is NULL
-- Bài 9
SELECT 
    DATE_FORMAT(o.order_date, '%m/%Y') AS `Thang_Nam`,
    SUM(oi.quantity * oi.price) AS `Tổng doanh thu`,
    COUNT(DISTINCT o.id) AS `Số đơn hàng`,
    SUM(oi.quantity * oi.price) / COUNT(DISTINCT o.id) AS `Giá trị đơn trung bình`
FROM orders o
JOIN order_items oi ON o.id = oi.order_id
WHERE o.order_date BETWEEN '2025-12-01' AND '2026-01-31'
GROUP BY `Thang_Nam`
ORDER BY MIN(o.order_date) DESC;
-- Bài 10
SELECT 
    u.full_name,
    COUNT(o.id) AS `Số đơn hàng`,
    SUM(oi.quantity * oi.price) AS `Tổng chi tiêu`
FROM users u
JOIN orders o ON u.id = o.user_id
JOIN order_items oi ON o.id = oi.order_id
WHERE o.order_date >= '2026-01-01' AND o.order_date <= '2026-01-31'
GROUP BY u.id, u.full_name
HAVING `Số đơn hàng` >= 2 AND `Tổng chi tiêu` >= 30000000;