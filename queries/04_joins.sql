-- [J01] Клиент пен тапсырыс
SELECT c.customer_id,c.first_name,o.order_id,o.ordered_on FROM customers c INNER JOIN orders o ON o.customer_id=c.customer_id ORDER BY o.order_id LIMIT 10;

-- [J02] Сәтті сатып алуы жоқ клиенттер
SELECT c.customer_id,c.first_name FROM customers c LEFT JOIN orders o ON o.customer_id=c.customer_id AND o.status='paid' WHERE o.order_id IS NULL ORDER BY c.customer_id;

-- [J03] Барлық санат пен тауар саны
SELECT c.name,COUNT(p.product_id) AS products FROM products p RIGHT JOIN categories c ON c.category_id=p.category_id GROUP BY c.category_id,c.name ORDER BY c.category_id;

-- [J04] Тапсырыс пен төлемді толық салыстыру
SELECT COALESCE(o.status,'no_order') AS status, COUNT(*) AS records,COUNT(p.payment_id) AS payments FROM orders o FULL OUTER JOIN payments p ON p.order_id=o.order_id GROUP BY o.status ORDER BY status;

-- [J05] Тапсырыс жолы, клиент, тауар және санат
SELECT o.order_id, c.first_name, p.name AS product, cat.name AS category, i.quantity FROM order_items i INNER JOIN orders o ON o.order_id=i.order_id INNER JOIN customers c ON c.customer_id=o.customer_id INNER JOIN products p ON p.product_id=i.product_id INNER JOIN categories cat ON cat.category_id=p.category_id ORDER BY i.item_id LIMIT 12;

-- [J06] Промокод, жеңілдік және тапсырыс саны
SELECT cp.code,d.percent_off,COUNT(o.order_id) AS orders FROM coupons cp INNER JOIN discounts d ON d.discount_id=cp.discount_id LEFT JOIN orders o ON o.coupon_id=cp.coupon_id AND o.status='paid' GROUP BY cp.code,d.percent_off ORDER BY orders DESC,cp.code;

-- [J07] Қайтарылған тауардың аты мен сомасы
SELECT rt.return_id,p.name,ri.quantity,ri.refund_amount FROM returns rt INNER JOIN return_items ri ON ri.return_id=rt.return_id INNER JOIN order_items i ON i.item_id=ri.item_id INNER JOIN products p ON p.product_id=i.product_id WHERE rt.status='approved' ORDER BY rt.return_id LIMIT 10;

-- [J08] Тауар санаттарының пікір бағасы
SELECT c.name,COUNT(rv.review_id) AS reviews,ROUND(AVG(rv.rating),2) AS avg_rating FROM categories c LEFT JOIN products p ON p.category_id=c.category_id LEFT JOIN order_items i ON i.product_id=p.product_id LEFT JOIN reviews rv ON rv.item_id=i.item_id GROUP BY c.category_id,c.name ORDER BY c.category_id;
