USE EcommerceAnalysis;

-- datatype of all customer table attributes
-- get time range between orders were placed
-- count the cities and states of customers who ordered during the given period

Select * from customers;

Select min(dbo.[orders (1)].order_purchase_timestamp) as startDate,
max(order_purchase_timestamp) as endDate
from dbo.[orders (1)];

Select count(distinct(dbo.customers.customer_city)) as city, 
count(distinct(dbo.customers.customer_state)) as state
from dbo.customers;

-- growing trend in no of orders placed over the past years
-- monthly seasonality in terms of order being placed; no of orders placed per month
-- according to timestamp at what time customers place order

select DISTINCT(DATEPART(YEAR, order_purchase_timestamp)) as year,
Count(order_id) as order_num
FROM DBO.[orders (1)]
Group by order_purchase_timestamp
order by year desc;

select distinct(DATEPART(MONTH, order_purchase_timestamp))  as month,
DATEPART(YEAR, order_purchase_timestamp) as year,
Count(order_id) as order_num
FROM DBO.[orders (1)]
Group by order_purchase_timestamp
order by year desc;

-- 0-6 hrs : Dawn
-- 7-12 hrs : Mornings
-- 13-18 hrs : Afternoon
-- 19-23 hrs : Night

select distinct(DATEPART(hour, order_purchase_timestamp)) as hourPart,
Count(*) as order_num
from DBO.[orders (1)]
Group by order_purchase_timestamp
order by hourPart desc;

-- 1. Get the month on month no. of orders placed in each state.
-- 2. How are the customers distributed across all the states.

select DATEPART(year, order_purchase_timestamp) as year,
DATEPART(month, order_purchase_timestamp) as month,
Count(order_id) as num_orders
from DBO.[orders (1)]
group by order_purchase_timestamp
order by year;

select customer_city,customer_state,
COUNT(DISTINCT customer_id) as customer_count
from customers
group by customer_city,customer_state
order by customer_count DESC;

-- get % incs in the cost of orders from year 2017 to 2018, include month between jan to aug only

-- calculate total payments per year
-- create cte for lead function to calculate total previous year payment
-- calculate percentage

With yearly_totals as(
select SUM(p.payment_value) as total_payment, DATEPART(year, o.order_purchase_timestamp) as year
from EcommerceAnalysis.dbo.payments p
JOIN EcommerceAnalysis.dbo.[orders (1)] o ON o.order_id = p.order_id
WHERE DATEPART(year, o.order_purchase_timestamp) IN (2017,2018)
AND DATEPART(month, o.order_purchase_timestamp) between 1 and 8 
GROUP BY DATEPART(year, o.order_purchase_timestamp)),
yearly_comparisons as(
SELECT 
year,total_payment,
LEAD(total_payment) over (order by year desc) as prev_year_payment
from yearly_totals)
Select round(((total_payment - prev_year_payment)/ prev_year_payment)*100,2)from yearly_comparisons;

-- total and avergae value of order price for each state
select
SUM(oi.price) as total_payment, AVG(oi.price) as average_value, c.customer_state
from EcommerceAnalysis.dbo.[orders (1)] o
JOIN EcommerceAnalysis.dbo.order_items oi ON oi.order_id = o.order_id
JOIN EcommerceAnalysis.dbo.customers c ON c.customer_id = o.customer_id
Group by customer_state, price
order by customer_state;

-- total and avergae value of order freight for each state
select
c.customer_state,
SUM(oi.price) as total_payment, AVG(oi.price) as average_value,
AVG(freight_value) as avg_freight,
SUM(freight_value) as sum_freight
from EcommerceAnalysis.dbo.[orders (1)] o
JOIN EcommerceAnalysis.dbo.order_items oi ON oi.order_id = o.order_id
JOIN EcommerceAnalysis.dbo.customers c ON c.customer_id = o.customer_id
Group by customer_state
order by customer_state;

-- calculate days between to deliver each order from the order's purchase date as delivery time.
-- calculate the difference in days between estimated and actual delivery date of an order

-- calculate days between purchasing, delivering and estimated delivery

select order_id,
DATEDIFF(day, order_delivered_customer_date, order_purchase_timestamp) as days_to_delivery, 
DATEDIFF(day,order_delivered_customer_date, order_estimated_delivery_date) as diff_estimated_delivery
from EcommerceAnalysis.dbo.[orders (1)];

-- the top 5 states with the highest and lowest average freight values
SELECT TOP 5 c.customer_state,
AVG(freight_value) as avg_freight
from EcommerceAnalysis.dbo.[orders (1)] o
JOIN EcommerceAnalysis.dbo.order_items oi ON oi.order_id = o.order_id
JOIN EcommerceAnalysis.dbo.customers c ON c.customer_id = o.customer_id
Group by customer_state
order by avg_freight DESC;

-- the top 5 states with the highest and lowest average delivery time s
SELECT TOP 5 c.customer_state,
(AVG(DATEPART(DAY, o.order_delivered_customer_date) - DATEPART(DAY, o.order_purchase_timestamp))) as
avg_time_to_delivery
from EcommerceAnalysis.dbo.[orders (1)] o
JOIN EcommerceAnalysis.dbo.order_items oi ON oi.order_id = o.order_id
JOIN EcommerceAnalysis.dbo.customers c ON c.customer_id = o.customer_id
Group by customer_state
order by avg_time_to_delivery ASC;

-- find month on month number of orders placed using different payment type
SELECT payment_type, DATEPART(MONTH, o.order_purchase_timestamp) as month,
DATEPART(YEAR, o.order_purchase_timestamp) as year
from EcommerceAnalysis.dbo.[orders (1)] o
JOIN EcommerceAnalysis.dbo.payments p ON p.order_id = o.order_id
GROUP BY payment_type, order_purchase_timestamp
order by month, payment_type;

-- No. of order placed on the basis of the payment installments that have been paid
SELECT  p.payment_installments, COUNT(DISTINCT(o.order_id)) as num_orders
from EcommerceAnalysis.dbo.[orders (1)] o
JOIN EcommerceAnalysis.dbo.payments p ON p.order_id = o.order_id
GROUP BY o.order_id, p.payment_installments
order by o.order_id;







