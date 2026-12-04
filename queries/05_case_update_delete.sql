-- [C01] Тапсырыс күйін қазақша көрсету
SELECT order_id, CASE WHEN status='paid' THEN 'Төленді' ELSE 'Бас тартылды' END AS status_kz FROM orders ORDER BY order_id LIMIT 10;

-- [C02] Баға деңгейлері
SELECT name,price, CASE WHEN price>=3500 THEN 'Жоғары' WHEN price>=1500 THEN 'Орташа' ELSE 'Қолжетімді' END AS price_group FROM products ORDER BY product_id LIMIT 10;

-- [C03] Пікір санаты
SELECT review_id,rating,CASE WHEN rating>=4 THEN 'Жақсы' ELSE 'Орташа' END AS rating_group FROM reviews ORDER BY review_id LIMIT 10;

-- [C04] Тапсырыс сомасын топтау
SELECT order_id,amount,CASE WHEN amount >= 25000 THEN 'Ірі чек' ELSE 'Қалыпты чек' END AS order_group FROM payments ORDER BY order_id LIMIT 10;

-- [D01] Өзгерістерді тек уақытша кестеде көрсету
BEGIN;
CREATE TEMP TABLE demo_customers AS SELECT customer_id, marketing_opt_in FROM customers WHERE customer_id <= 6;
ALTER TABLE demo_customers ADD COLUMN note TEXT DEFAULT 'Бастапқы мән';
ALTER TABLE demo_customers RENAME COLUMN note TO customer_note;
UPDATE demo_customers SET customer_note = CASE WHEN marketing_opt_in THEN 'Хабарлама алады' ELSE 'Хабарлама алмайды' END;
UPDATE demo_customers SET marketing_opt_in = TRUE, customer_note = 'Келісім жаңартылды' WHERE customer_id = 4;
DELETE FROM demo_customers WHERE customer_id = 6 AND marketing_opt_in;
SELECT * FROM demo_customers ORDER BY customer_id;
DROP TABLE demo_customers;
ROLLBACK;
