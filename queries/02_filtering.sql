-- [F01] Белсенді әрі орташа бағалы тауарлар
SELECT sku, name, price FROM products WHERE active AND price BETWEEN 1500 AND 2500 ORDER BY price,sku LIMIT 10;

-- [F02] Алматы немесе Астанадағы негізгі мекенжайлар
SELECT address_id, city FROM customer_addresses WHERE (city = 'Алматы' OR city = 'Астана') AND is_primary ORDER BY address_id LIMIT 10;

-- [F03] Бас тартылмаған қыркүйек тапсырыстары
SELECT order_id, ordered_on FROM orders WHERE NOT (status = 'cancelled') AND ordered_on BETWEEN '2026-09-01' AND '2026-09-30' ORDER BY ordered_on,order_id LIMIT 10;

-- [F04] Карта және QR төлемдері
SELECT payment_id, method, amount FROM payments WHERE method IN ('card','qr') ORDER BY payment_id LIMIT 10;

-- [F05] Дәптер түрлері
SELECT sku, name FROM products WHERE name LIKE 'Дәптер%' ORDER BY sku;

-- [F06] Код қолданылған тапсырыстар
SELECT order_id, coupon_id FROM orders WHERE coupon_id IS NOT NULL ORDER BY order_id LIMIT 10;

-- [F07] Жоғары бағаланған тауар пікірлері
SELECT review_id, rating, comment FROM reviews WHERE rating >= 4 ORDER BY rating DESC,review_id LIMIT 10;

-- [F08] Сатып алушының себетке қосу әрекеттері
SELECT activity_id, customer_id, product_id FROM customer_activity WHERE event_type = 'cart' ORDER BY activity_id LIMIT 10;
