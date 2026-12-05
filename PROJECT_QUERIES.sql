USE tata1mg_db;

#Total orders, delivered orders, revenue and AOV of oct 2026

Select Count(order_id) total_orders From orders
 Where Year(order_datetime) = 2026 AND Month(order_datetime) = 10;

Select Count(order_id) delivered_orders From orders where order_status = "Delivered" and
Year(order_datetime) = 2026 AND Month(order_datetime) = 10;

select sum(order_value) revenue  From orders where order_status = "Delivered"
AND Year(order_datetime) = 2026 AND Month(order_datetime) = 10;

Select Round(sum(order_value)/count(order_id),2) Average_order_value from orders
Where Year(order_datetime) = 2026 AND Month(order_datetime) = 10;

#TOTAL 10 cities by total orders and % share of these cities to total orders

Select * from customers;
Select * from cities;
Select * from orders;

Select cities.city_name,
Count(orders.order_id) total_orders,
concat(round((Count(orders.order_id) / (Select count(order_id) from orders))*100,2),"%") 
From cities join customers
On cities.city_id = customers.city_id
Join orders
ON customers.customer_id = orders.customer_id
Group by cities.city_name;


#For each express cities, find % of express orders delivered after 60 mins
with cte1 as (Select cities.city_name, timestampdiff(minute, orders.order_datetime, orders.delivered_datetime) minutes_taken
From cities join customers
using(city_id)
Join orders
using(customer_id)
Where orders.delivery_type = "Express")

Select city_name,
count(minutes_taken) express_orders,
round((sum(minutes_taken > 60)/count(minutes_taken))*100,2) percent_of_late_express_orders
from cte1
Group by city_name
order by percent_of_late_express_orders;



#Compare Fever and cold sales in sep-oct 2026 with Sep-OCt 2025, YoY Growth

Select * from products;
Select * from orders;
Select * from order_items;

With cte1 as (Select cities.city_name,
orders.order_datetime,
order_items.quantity*order_items.unit_price as sales
From cities Join customers
Using (city_id)
Join orders
Using (customer_id)
Join order_items
using (order_id)
Join products
Using (product_id)
Where products.category = "Fever & Cold"
AND order_items.item_status = "fulfilled"),

cte2025 as (Select city_name, sum(sales) sales_25
From cte1 where order_datetime >= "2025-09-01" and order_datetime <= "2025-10-31"
group by city_name),

cte2026 as (Select city_name, sum(sales) sales_26
From cte1 where order_datetime >= "2026-09-01" and order_datetime <= "2026-10-31"
group by city_name)

SELECT
    cte2025.city_name,
    cte2025.sales_25,
    cte2026.sales_26,
Round(((cte2026.sales_26 - cte2025.sales_25)/cte2025.sales_25)*100,2) YOY_Growth
FROM cte2025
JOIN cte2026
using(city_name)
Order by YOY_Growth desc;


-- Q5: Count fever-panel test bookings per city per week since Aug 2026.
-- Flag weeks where bookings increased by more than 50% over the previous week.
-- Consider only weeks with at least 15 bookings.

WITH weekly AS (
    SELECT
        c.city_name,
        YEARWEEK(b.booking_datetime, 3) AS yr_wk,
        COUNT(*) AS bookings
    FROM lab_bookings b
    JOIN lab_tests t
        ON t.test_id = b.test_id
    JOIN phlebotomists ph
        ON ph.phlebotomist_id = b.phlebotomist_id
    JOIN cities c
        ON c.city_id = ph.city_id
    WHERE t.test_category = 'Fever Panel'
      AND b.booking_datetime >= '2026-08-01'
    GROUP BY c.city_name, YEARWEEK(b.booking_datetime, 3)
),

wow AS (
    SELECT *,
        LAG(bookings) OVER (
            PARTITION BY city_name
            ORDER BY yr_wk
        ) AS prev_week
    FROM weekly
)

SELECT
    city_name,
    yr_wk,
    prev_week,
    bookings,
    ROUND(
        100 * (bookings - prev_week) / prev_week, 2
    ) AS wow_growth_pct
FROM wow
WHERE bookings >= 15
  AND (bookings - prev_week) / prev_week > 0.50
ORDER BY yr_wk, city_name;


-- Q6: For Sep-Oct 2026, list Fever & Cold products marked Out of Stock,
-- with the number of affected orders and units lost, by city.
-- Show only combinations with 5 or more affected orders.

SELECT
    c.city_name,
    p.product_name,
    COUNT(DISTINCT oi.order_id) AS orders_affected,
    SUM(oi.quantity) AS units_lost
FROM order_items oi
JOIN orders o
    ON o.order_id = oi.order_id
JOIN products p
    ON p.product_id = oi.product_id
JOIN customers cu
    ON cu.customer_id = o.customer_id
JOIN cities c
    ON c.city_id = cu.city_id
WHERE oi.item_status = 'Out of Stock'
  AND p.category = 'Fever & Cold'
  AND o.order_datetime >= '2026-09-01'
  AND o.order_datetime < '2026-11-01'
GROUP BY c.city_name, p.product_name
HAVING COUNT(DISTINCT oi.order_id) >= 5
ORDER BY orders_affected DESC;


-- Q7: Rank phlebotomists within each city by completed collections.
-- Return ranks 1 to 3, including ties.
-- Completed means collection_status = 'Collected'.

WITH perf AS (
    SELECT
        c.city_name,
        ph.phlebotomist_id,
        ph.phlebotomist_name,
        SUM(b.collection_status = 'Collected') AS collected,
        SUM(b.collection_status = 'Missed') AS missed
    FROM lab_bookings b
    JOIN phlebotomists ph
        ON ph.phlebotomist_id = b.phlebotomist_id
    JOIN cities c
        ON c.city_id = ph.city_id
    GROUP BY
        c.city_name,
        ph.phlebotomist_id,
        ph.phlebotomist_name
),

ranked AS (
    SELECT *,
        DENSE_RANK() OVER (
            PARTITION BY city_name
            ORDER BY collected DESC
        ) AS rnk
    FROM perf
)

SELECT
    city_name,
    rnk,
    phlebotomist_name,
    collected,
    missed
FROM ranked
WHERE rnk <= 3
ORDER BY city_name, rnk;



-- Q8: By category, find the number of items switched to a cheaper generic,
-- percentage of items switched, and total customer savings.
-- substituted_from_product_id stores the original branded product.

SELECT
    bought.category,
    COUNT(*) AS total_items,

    SUM(oi.substituted_from_product_id IS NOT NULL)
        AS switched_items,

    ROUND(
        100 * SUM(oi.substituted_from_product_id IS NOT NULL)
        / COUNT(*), 2
    ) AS switched_pct,

    ROUND(
        SUM(
            CASE
                WHEN oi.substituted_from_product_id IS NOT NULL
                THEN (original.selling_price - oi.unit_price)
                     * oi.quantity
                ELSE 0
            END
        ), 2
    ) AS customer_savings

FROM order_items oi
JOIN products bought
    ON bought.product_id = oi.product_id
LEFT JOIN products original
    ON original.product_id = oi.substituted_from_product_id
WHERE oi.item_status = 'Fulfilled'
GROUP BY bought.category
ORDER BY customer_savings DESC;


-- Q1: For Pune's Express orders, find which hour of the day
-- has the highest average delivery time.

SELECT
    HOUR(o.order_datetime) AS order_hour,
    ROUND(
        AVG(
            TIMESTAMPDIFF(
                MINUTE,
                o.order_datetime,
                o.delivered_datetime
            )
        ), 2
    ) AS avg_delivery_minutes
FROM orders o
JOIN customers cu
    ON cu.customer_id = o.customer_id
JOIN cities c
    ON c.city_id = cu.city_id
WHERE c.city_name = 'Pune'
  AND o.delivery_type = 'Express'
  AND o.order_status = 'Delivered'
  AND o.delivered_datetime IS NOT NULL
GROUP BY HOUR(o.order_datetime)
ORDER BY avg_delivery_minutes DESC;


-- Q2: Which acquisition channel brings customers
-- with the highest average order value (AOV)?

SELECT
    cu.acquisition_channel,
    COUNT(*) AS total_orders,
    ROUND(AVG(o.order_value), 2) AS avg_order_value
FROM orders o
JOIN customers cu
    ON cu.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY cu.acquisition_channel
ORDER BY avg_order_value DESC;


-- Q3: Which lab tests have the highest share of
-- Missed or Rescheduled collections?

SELECT
    t.test_name,
    COUNT(*) AS total_bookings,

    SUM(
        b.collection_status IN ('Missed', 'Rescheduled')
    ) AS missed_rescheduled,

    ROUND(
        100 * SUM(
            b.collection_status IN ('Missed', 'Rescheduled')
        ) / COUNT(*), 2
    ) AS missed_rescheduled_pct

FROM lab_bookings b
JOIN lab_tests t
    ON t.test_id = b.test_id
GROUP BY t.test_id, t.test_name
ORDER BY missed_rescheduled_pct DESC;


-- Q4: Find customers who bought Diabetes medicines
-- in at least 3 distinct orders but placed no orders in October 2026.

SELECT
    cu.customer_id,
    cu.customer_name,
    COUNT(DISTINCT o.order_id) AS diabetes_orders
FROM customers cu
JOIN orders o
    ON o.customer_id = cu.customer_id
JOIN order_items oi
    ON oi.order_id = o.order_id
JOIN products p
    ON p.product_id = oi.product_id
WHERE p.category = 'Diabetes'
  AND oi.item_status = 'Fulfilled'
  AND o.order_status = 'Delivered'
  AND NOT EXISTS (
      SELECT 1
      FROM orders o2
      WHERE o2.customer_id = cu.customer_id
        AND o2.order_datetime >= '2026-10-01'
        AND o2.order_datetime < '2026-11-01'
  )
GROUP BY cu.customer_id, cu.customer_name
HAVING COUNT(DISTINCT o.order_id) >= 3
ORDER BY diabetes_orders DESC;


-- Q5: Are COD orders cancelled more often than UPI or Card orders?
-- Calculate cancellation percentage for each payment mode.

SELECT
    payment_mode,
    COUNT(*) AS total_orders,

    SUM(order_status = 'Cancelled') AS cancelled_orders,

    ROUND(
        100 * SUM(order_status = 'Cancelled') / COUNT(*), 2
    ) AS cancellation_pct

FROM orders
GROUP BY payment_mode
ORDER BY cancellation_pct DESC;




