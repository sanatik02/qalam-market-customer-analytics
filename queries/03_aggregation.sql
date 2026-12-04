-- [A01] Кемінде 2 тапсырыс төлеген клиенттер
SELECT customer_id, COUNT(*) AS purchases FROM orders WHERE status='paid' GROUP BY customer_id HAVING COUNT(*) >= 2 ORDER BY purchases DESC,customer_id;

-- [A02] 10 немесе одан көп позициясы бар тауарлар
SELECT oi.product_id, COUNT(*) AS lines, SUM(oi.quantity) AS units FROM order_items oi JOIN orders o ON o.order_id=oi.order_id WHERE o.status='paid' GROUP BY oi.product_id HAVING COUNT(*) >= 10 ORDER BY units DESC,oi.product_id;

-- [A03] Орташа төлемі 10000 теңгеден жоғары төлем әдістері
SELECT method, ROUND(AVG(amount),2) AS average_payment FROM payments WHERE paid_on < DATE '2026-10-01' GROUP BY method HAVING AVG(amount) > 10000 ORDER BY average_payment DESC,method;

-- [A04] Баға айырмасы бар санаттар
SELECT category_id, MIN(price) AS min_price, MAX(price) AS max_price FROM products WHERE active GROUP BY category_id HAVING MAX(price) > MIN(price) ORDER BY category_id;

-- [A05] Кемінде 5 негізгі мекенжайы бар қалалар
SELECT city, COUNT(*) AS addresses FROM customer_addresses WHERE is_primary GROUP BY city HAVING COUNT(*) >= 5 ORDER BY addresses DESC,city;
