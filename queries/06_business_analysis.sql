-- [Q01] RFM және VIP клиенттер
WITH approved_refunds AS (
    SELECT r.order_id, SUM(ri.refund_amount) AS refund
    FROM returns r JOIN return_items ri ON ri.return_id=r.return_id
    WHERE r.status='approved' AND r.requested_on < DATE '2026-10-01'
    GROUP BY r.order_id
), paid_orders AS (
    SELECT o.order_id,o.customer_id,o.coupon_id,o.ordered_on,p.amount,
           p.amount - COALESCE(r.refund,0) AS net_amount
    FROM orders o JOIN payments p ON p.order_id=o.order_id
    LEFT JOIN approved_refunds r ON r.order_id=o.order_id
    WHERE o.status='paid' AND p.paid_on < DATE '2026-10-01'
), rfm AS (
    SELECT c.customer_id, DATE '2026-10-01' - MAX(o.ordered_on) AS recency_days,
           COUNT(o.order_id) AS frequency, COALESCE(SUM(o.net_amount),0) AS monetary
    FROM customers c LEFT JOIN paid_orders o ON o.customer_id=c.customer_id
    WHERE c.registered_on < DATE '2026-10-01'
    GROUP BY c.customer_id
), classified AS (
    SELECT rfm.*, CASE
        WHEN frequency=0 THEN 6
        WHEN recency_days>=90 THEN 5
        WHEN recency_days>=60 THEN 4
        WHEN frequency>=5 AND monetary>=80000 THEN 1
        WHEN frequency>=2 THEN 2
        ELSE 3 END AS segment_id
    FROM rfm
)
SELECT x.customer_id, x.recency_days,x.frequency,x.monetary,s.name AS segment FROM classified x JOIN customer_segments s ON s.segment_id=x.segment_id ORDER BY s.priority,x.monetary DESC,x.customer_id;

-- [Q02] Сегменттердің таза түсімі
WITH approved_refunds AS (
    SELECT r.order_id, SUM(ri.refund_amount) AS refund
    FROM returns r JOIN return_items ri ON ri.return_id=r.return_id
    WHERE r.status='approved' AND r.requested_on < DATE '2026-10-01'
    GROUP BY r.order_id
), paid_orders AS (
    SELECT o.order_id,o.customer_id,o.coupon_id,o.ordered_on,p.amount,
           p.amount - COALESCE(r.refund,0) AS net_amount
    FROM orders o JOIN payments p ON p.order_id=o.order_id
    LEFT JOIN approved_refunds r ON r.order_id=o.order_id
    WHERE o.status='paid' AND p.paid_on < DATE '2026-10-01'
), rfm AS (
    SELECT c.customer_id, DATE '2026-10-01' - MAX(o.ordered_on) AS recency_days,
           COUNT(o.order_id) AS frequency, COALESCE(SUM(o.net_amount),0) AS monetary
    FROM customers c LEFT JOIN paid_orders o ON o.customer_id=c.customer_id
    WHERE c.registered_on < DATE '2026-10-01'
    GROUP BY c.customer_id
), classified AS (
    SELECT rfm.*, CASE
        WHEN frequency=0 THEN 6
        WHEN recency_days>=90 THEN 5
        WHEN recency_days>=60 THEN 4
        WHEN frequency>=5 AND monetary>=80000 THEN 1
        WHEN frequency>=2 THEN 2
        ELSE 3 END AS segment_id
    FROM rfm
)
SELECT s.name AS segment,COUNT(*) AS customers,SUM(x.monetary) AS net_revenue,ROUND(AVG(x.monetary),2) AS avg_clv FROM classified x JOIN customer_segments s ON s.segment_id=x.segment_id GROUP BY s.name ORDER BY net_revenue DESC,s.name;

-- [Q03] Тарихи CLV және қайталама сатып алу
WITH approved_refunds AS (
    SELECT r.order_id, SUM(ri.refund_amount) AS refund
    FROM returns r JOIN return_items ri ON ri.return_id=r.return_id
    WHERE r.status='approved' AND r.requested_on < DATE '2026-10-01'
    GROUP BY r.order_id
), paid_orders AS (
    SELECT o.order_id,o.customer_id,o.coupon_id,o.ordered_on,p.amount,
           p.amount - COALESCE(r.refund,0) AS net_amount
    FROM orders o JOIN payments p ON p.order_id=o.order_id
    LEFT JOIN approved_refunds r ON r.order_id=o.order_id
    WHERE o.status='paid' AND p.paid_on < DATE '2026-10-01'
), rfm AS (
    SELECT c.customer_id, DATE '2026-10-01' - MAX(o.ordered_on) AS recency_days,
           COUNT(o.order_id) AS frequency, COALESCE(SUM(o.net_amount),0) AS monetary
    FROM customers c LEFT JOIN paid_orders o ON o.customer_id=c.customer_id
    WHERE c.registered_on < DATE '2026-10-01'
    GROUP BY c.customer_id
), classified AS (
    SELECT rfm.*, CASE
        WHEN frequency=0 THEN 6
        WHEN recency_days>=90 THEN 5
        WHEN recency_days>=60 THEN 4
        WHEN frequency>=5 AND monetary>=80000 THEN 1
        WHEN frequency>=2 THEN 2
        ELSE 3 END AS segment_id
    FROM rfm
)
SELECT COUNT(*) AS buyers,COUNT(*) FILTER (WHERE frequency>=2) AS repeat_buyers,
       ROUND(100.0*COUNT(*) FILTER (WHERE frequency>=2)/NULLIF(COUNT(*),0),2) AS repeat_pct,
       ROUND(AVG(monetary),2) AS historical_clv
FROM rfm WHERE frequency>0;

-- [Q04] Пассивті сатып алушылардың үлесі
WITH approved_refunds AS (
    SELECT r.order_id, SUM(ri.refund_amount) AS refund
    FROM returns r JOIN return_items ri ON ri.return_id=r.return_id
    WHERE r.status='approved' AND r.requested_on < DATE '2026-10-01'
    GROUP BY r.order_id
), paid_orders AS (
    SELECT o.order_id,o.customer_id,o.coupon_id,o.ordered_on,p.amount,
           p.amount - COALESCE(r.refund,0) AS net_amount
    FROM orders o JOIN payments p ON p.order_id=o.order_id
    LEFT JOIN approved_refunds r ON r.order_id=o.order_id
    WHERE o.status='paid' AND p.paid_on < DATE '2026-10-01'
), rfm AS (
    SELECT c.customer_id, DATE '2026-10-01' - MAX(o.ordered_on) AS recency_days,
           COUNT(o.order_id) AS frequency, COALESCE(SUM(o.net_amount),0) AS monetary
    FROM customers c LEFT JOIN paid_orders o ON o.customer_id=c.customer_id
    WHERE c.registered_on < DATE '2026-10-01'
    GROUP BY c.customer_id
), classified AS (
    SELECT rfm.*, CASE
        WHEN frequency=0 THEN 6
        WHEN recency_days>=90 THEN 5
        WHEN recency_days>=60 THEN 4
        WHEN frequency>=5 AND monetary>=80000 THEN 1
        WHEN frequency>=2 THEN 2
        ELSE 3 END AS segment_id
    FROM rfm
)
SELECT COUNT(*) AS buyers,COUNT(*) FILTER (WHERE recency_days>=90) AS inactive_buyers,
       ROUND(100.0*COUNT(*) FILTER (WHERE recency_days>=90)/NULLIF(COUNT(*),0),2) AS churn_proxy_pct
FROM rfm WHERE frequency>0;

-- [Q05] Айлық орташа чек
WITH approved_refunds AS (
    SELECT r.order_id, SUM(ri.refund_amount) AS refund
    FROM returns r JOIN return_items ri ON ri.return_id=r.return_id
    WHERE r.status='approved' AND r.requested_on < DATE '2026-10-01'
    GROUP BY r.order_id
), paid_orders AS (
    SELECT o.order_id,o.customer_id,o.coupon_id,o.ordered_on,p.amount,
           p.amount - COALESCE(r.refund,0) AS net_amount
    FROM orders o JOIN payments p ON p.order_id=o.order_id
    LEFT JOIN approved_refunds r ON r.order_id=o.order_id
    WHERE o.status='paid' AND p.paid_on < DATE '2026-10-01'
), rfm AS (
    SELECT c.customer_id, DATE '2026-10-01' - MAX(o.ordered_on) AS recency_days,
           COUNT(o.order_id) AS frequency, COALESCE(SUM(o.net_amount),0) AS monetary
    FROM customers c LEFT JOIN paid_orders o ON o.customer_id=c.customer_id
    WHERE c.registered_on < DATE '2026-10-01'
    GROUP BY c.customer_id
), classified AS (
    SELECT rfm.*, CASE
        WHEN frequency=0 THEN 6
        WHEN recency_days>=90 THEN 5
        WHEN recency_days>=60 THEN 4
        WHEN frequency>=5 AND monetary>=80000 THEN 1
        WHEN frequency>=2 THEN 2
        ELSE 3 END AS segment_id
    FROM rfm
)
SELECT TO_CHAR(ordered_on,'YYYY-MM') AS month,COUNT(*) AS orders,
       SUM(net_amount) AS net_revenue,ROUND(AVG(net_amount),2) AS average_check
FROM paid_orders GROUP BY TO_CHAR(ordered_on,'YYYY-MM') ORDER BY month;

-- [Q06] Промокод қолданылған және қолданылмаған тапсырыстар
WITH approved_refunds AS (
    SELECT r.order_id, SUM(ri.refund_amount) AS refund
    FROM returns r JOIN return_items ri ON ri.return_id=r.return_id
    WHERE r.status='approved' AND r.requested_on < DATE '2026-10-01'
    GROUP BY r.order_id
), paid_orders AS (
    SELECT o.order_id,o.customer_id,o.coupon_id,o.ordered_on,p.amount,
           p.amount - COALESCE(r.refund,0) AS net_amount
    FROM orders o JOIN payments p ON p.order_id=o.order_id
    LEFT JOIN approved_refunds r ON r.order_id=o.order_id
    WHERE o.status='paid' AND p.paid_on < DATE '2026-10-01'
), rfm AS (
    SELECT c.customer_id, DATE '2026-10-01' - MAX(o.ordered_on) AS recency_days,
           COUNT(o.order_id) AS frequency, COALESCE(SUM(o.net_amount),0) AS monetary
    FROM customers c LEFT JOIN paid_orders o ON o.customer_id=c.customer_id
    WHERE c.registered_on < DATE '2026-10-01'
    GROUP BY c.customer_id
), classified AS (
    SELECT rfm.*, CASE
        WHEN frequency=0 THEN 6
        WHEN recency_days>=90 THEN 5
        WHEN recency_days>=60 THEN 4
        WHEN frequency>=5 AND monetary>=80000 THEN 1
        WHEN frequency>=2 THEN 2
        ELSE 3 END AS segment_id
    FROM rfm
)
SELECT CASE WHEN coupon_id IS NULL THEN 'Кодсыз' ELSE 'Кодпен' END AS promo,
       COUNT(*) AS orders,ROUND(AVG(net_amount),2) AS average_check,SUM(net_amount) AS net_revenue
FROM paid_orders GROUP BY promo ORDER BY orders DESC;

-- [Q07] Әр промокод бойынша қолдану және жеңілдік
WITH approved_refunds AS (
    SELECT r.order_id, SUM(ri.refund_amount) AS refund
    FROM returns r JOIN return_items ri ON ri.return_id=r.return_id
    WHERE r.status='approved' AND r.requested_on < DATE '2026-10-01'
    GROUP BY r.order_id
), paid_orders AS (
    SELECT o.order_id,o.customer_id,o.coupon_id,o.ordered_on,p.amount,
           p.amount - COALESCE(r.refund,0) AS net_amount
    FROM orders o JOIN payments p ON p.order_id=o.order_id
    LEFT JOIN approved_refunds r ON r.order_id=o.order_id
    WHERE o.status='paid' AND p.paid_on < DATE '2026-10-01'
), rfm AS (
    SELECT c.customer_id, DATE '2026-10-01' - MAX(o.ordered_on) AS recency_days,
           COUNT(o.order_id) AS frequency, COALESCE(SUM(o.net_amount),0) AS monetary
    FROM customers c LEFT JOIN paid_orders o ON o.customer_id=c.customer_id
    WHERE c.registered_on < DATE '2026-10-01'
    GROUP BY c.customer_id
), classified AS (
    SELECT rfm.*, CASE
        WHEN frequency=0 THEN 6
        WHEN recency_days>=90 THEN 5
        WHEN recency_days>=60 THEN 4
        WHEN frequency>=5 AND monetary>=80000 THEN 1
        WHEN frequency>=2 THEN 2
        ELSE 3 END AS segment_id
    FROM rfm
)
, line_discounts AS (
    SELECT order_id,SUM(unit_discount*quantity) AS discount_total
    FROM order_items GROUP BY order_id
)
SELECT c.code,COUNT(p.order_id) AS used,COALESCE(SUM(l.discount_total),0) AS discounts,
       COALESCE(SUM(p.net_amount),0) AS net_revenue
FROM coupons c LEFT JOIN paid_orders p ON p.coupon_id=c.coupon_id
LEFT JOIN line_discounts l ON l.order_id=p.order_id
GROUP BY c.code ORDER BY used DESC,c.code;

-- [Q08] Арналар бойынша тіркелу және сатып алу
WITH approved_refunds AS (
    SELECT r.order_id, SUM(ri.refund_amount) AS refund
    FROM returns r JOIN return_items ri ON ri.return_id=r.return_id
    WHERE r.status='approved' AND r.requested_on < DATE '2026-10-01'
    GROUP BY r.order_id
), paid_orders AS (
    SELECT o.order_id,o.customer_id,o.coupon_id,o.ordered_on,p.amount,
           p.amount - COALESCE(r.refund,0) AS net_amount
    FROM orders o JOIN payments p ON p.order_id=o.order_id
    LEFT JOIN approved_refunds r ON r.order_id=o.order_id
    WHERE o.status='paid' AND p.paid_on < DATE '2026-10-01'
), rfm AS (
    SELECT c.customer_id, DATE '2026-10-01' - MAX(o.ordered_on) AS recency_days,
           COUNT(o.order_id) AS frequency, COALESCE(SUM(o.net_amount),0) AS monetary
    FROM customers c LEFT JOIN paid_orders o ON o.customer_id=c.customer_id
    WHERE c.registered_on < DATE '2026-10-01'
    GROUP BY c.customer_id
), classified AS (
    SELECT rfm.*, CASE
        WHEN frequency=0 THEN 6
        WHEN recency_days>=90 THEN 5
        WHEN recency_days>=60 THEN 4
        WHEN frequency>=5 AND monetary>=80000 THEN 1
        WHEN frequency>=2 THEN 2
        ELSE 3 END AS segment_id
    FROM rfm
)
SELECT s.name AS source,COUNT(*) AS registered,
       COUNT(*) FILTER (WHERE r.frequency>0) AS buyers,
       ROUND(100.0*COUNT(*) FILTER (WHERE r.frequency>0)/COUNT(*),2) AS buyer_pct
FROM rfm r JOIN customers c ON c.customer_id=r.customer_id
JOIN registration_sources s ON s.source_id=c.source_id
GROUP BY s.name ORDER BY buyer_pct DESC,s.name;

-- [Q09] Қайтарылған қаражат пен төлемдерді салыстыру
WITH approved_refunds AS (
    SELECT r.order_id, SUM(ri.refund_amount) AS refund
    FROM returns r JOIN return_items ri ON ri.return_id=r.return_id
    WHERE r.status='approved' AND r.requested_on < DATE '2026-10-01'
    GROUP BY r.order_id
), paid_orders AS (
    SELECT o.order_id,o.customer_id,o.coupon_id,o.ordered_on,p.amount,
           p.amount - COALESCE(r.refund,0) AS net_amount
    FROM orders o JOIN payments p ON p.order_id=o.order_id
    LEFT JOIN approved_refunds r ON r.order_id=o.order_id
    WHERE o.status='paid' AND p.paid_on < DATE '2026-10-01'
), rfm AS (
    SELECT c.customer_id, DATE '2026-10-01' - MAX(o.ordered_on) AS recency_days,
           COUNT(o.order_id) AS frequency, COALESCE(SUM(o.net_amount),0) AS monetary
    FROM customers c LEFT JOIN paid_orders o ON o.customer_id=c.customer_id
    WHERE c.registered_on < DATE '2026-10-01'
    GROUP BY c.customer_id
), classified AS (
    SELECT rfm.*, CASE
        WHEN frequency=0 THEN 6
        WHEN recency_days>=90 THEN 5
        WHEN recency_days>=60 THEN 4
        WHEN frequency>=5 AND monetary>=80000 THEN 1
        WHEN frequency>=2 THEN 2
        ELSE 3 END AS segment_id
    FROM rfm
)
SELECT COUNT(*) AS paid_orders,SUM(amount) AS gross,SUM(amount-net_amount) AS refunds,
       SUM(net_amount) AS net,ROUND(100.0*SUM(amount-net_amount)/SUM(amount),2) AS refund_pct
FROM paid_orders;

-- [Q10] Төлем, промокод және қайтарым сәйкестігін тексеру
SELECT
 (SELECT COUNT(*) FROM orders o LEFT JOIN payments p ON p.order_id=o.order_id
  WHERE (o.status='paid' AND p.payment_id IS NULL)
     OR (o.status='cancelled' AND p.payment_id IS NOT NULL)
     OR p.paid_on<o.ordered_on) AS bad_payment_status,
 (SELECT COUNT(*) FROM payments p LEFT JOIN (
      SELECT order_id,SUM(quantity*(unit_price-unit_discount)) AS expected FROM order_items GROUP BY order_id
  ) i ON i.order_id=p.order_id WHERE p.amount IS DISTINCT FROM i.expected) AS bad_payment_amount,
 (SELECT COUNT(*) FROM return_items ri JOIN returns r ON r.return_id=ri.return_id
  JOIN order_items i ON i.item_id=ri.item_id
  JOIN orders o ON o.order_id=r.order_id
  WHERE i.order_id<>r.order_id OR ri.quantity>i.quantity OR o.status<>'paid'
     OR r.requested_on<o.ordered_on OR ri.refund_amount<>ri.quantity*(i.unit_price-i.unit_discount)) AS bad_returns,
 (SELECT COUNT(*) FROM orders o JOIN coupons c ON c.coupon_id=o.coupon_id
  JOIN discounts d ON d.discount_id=c.discount_id
  WHERE NOT c.active OR o.ordered_on NOT BETWEEN d.starts_on AND d.ends_on
     OR o.ordered_on<c.issued_on) AS bad_coupons;
