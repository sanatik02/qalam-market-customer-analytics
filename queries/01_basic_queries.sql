-- [B01] Тауар каталогы
SELECT sku, name, price FROM products ORDER BY product_id LIMIT 10;

-- [B02] Мекенжайлардағы қалалар
SELECT DISTINCT city FROM customer_addresses ORDER BY city;

-- [B03] Әр позицияның толық құны
SELECT item_id, quantity, unit_price, quantity * (unit_price-unit_discount) AS line_total FROM order_items ORDER BY item_id LIMIT 10;
