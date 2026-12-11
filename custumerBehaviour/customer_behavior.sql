select * from customer limit 20

--what is the total revenue of gender by male vs female
select gender, SUM(purchase_amount) as revenue
from customer
group by gender

--which customer use a discount but still spent more then the average purchase amount
select customer_id, purchase_amount
from customer
where discount_applied = 'Yes' and purchase_amount >= (select AVG(purchase_amount) from customer)

--which are the top 5 products with the highest average review rating
select item_purchased, ROUND(AVG(review_rating :: numeric),2) as "Average Product Rating"
from customer
group by item_purchased
order by AVG(review_rating) desc
limit 5;

--compare the average purchase amount between standard and express shipping
select shipping_type, AVG(purchase_amount)
from customer
where shipping_type in ('Standard' , 'Express')
group by shipping_type

--check between sub and non-sub customer revenue
select subscription_status, COUNT(customer_id) as total_customer,
ROUND(AVG(purchase_amount),2) as avg_spend,
ROUND(SUM(purchase_amount),2) as total_revenue
from customer
group by subscription_status
order by total_revenue, avg_spend desc;

--which product has highest amount of purchase with discount
select item_purchased,
ROUND(100* SUM(CASE WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END)/COUNT(*),2) as discount_rate
from customer
group by item_purchased
order by discount_rate desc limit 5;

--segment customer into new, returning and loyal based on their total
with customer_type as (
select customer_id, previous_purchases,
CASE 
	when previous_purchases = 1 THEN 'New'
	when previous_purchases BETWEEN 2 AND 10 THEN 'Returning'
	ELSE 'Loyal'
	End AS customer_segment
from customer
)

select customer_segment, COUNT(*) AS "Number Of Customer"
from customer_type
group by customer_segment


--what are the top 3 most purchase product
with item_counts as (
select category, item_purchased, COUNT(customer_id) as total_orders,
ROW_NUMBER() OVER(partition by category order by COUNT(customer_id)DESC) as item_rank
from customer
group by category, item_purchased
)

select item_rank, category, item_purchased, total_orders
from item_counts
where item_rank <= 3;

-- are customer are repeat buyer more than 5 previous purchase also likely to subscribers
select subscription_status,
COUNT(customer_id) as repeat_buyers
from customer
where previous_purchases > 5
group by subscription_status

--what is the revenue of each age group
select age_group,
SUM(purchase_amount) as total_revenue
from customer
group by age_group
order by total_revenue desc;

