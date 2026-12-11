/*
1.finding the 
	1.finding total orders placed in 2026 october
	2.delivered order
	3.revenue generated whose delivered
	4.aov
*/

select count(*) as total_orders from 
orders where format(datetrunc(month,order_datetime),'yyyy-MM')='2026-10';

select count(*) as delivered_orders from 
orders where format(datetrunc(month,delivered_datetime),'yyyy-MM')='2026-10' 
and order_status='delivered';

select round(sum(isnull(order_value,0)),-5) as total_revenue,
cast(round(avg(order_value),2) as float) as aov
from orders where
format(datetrunc(month,delivered_datetime),'yyyy-MM')='2026-10'
and order_status='delivered';


/*
2.find the top 10 cities based on total no.of orders and their share in that orders
*/

select top 10
city_name,count(*) as total_orders,concat(cast(round(cast(count(*) as decimal)/(select count(*) from orders)*100,2) as float),'%') as market_share
from orders o
inner join customers c
on o.customer_id=c.customer_id
inner join cities s
on s.city_id=c.city_id
group by city_name order by count(*) desc


/*
    3.find the cities with count of orders where express delivery is accessible and express option picked
	but delivery taking >60 minutes and also how many are >60 percent from their express orders
*/


select city_name,
count(case when datediff(minute,order_datetime,delivered_datetime)>60 then order_id end) as late_orders,
concat(round(count(case when datediff(minute,order_datetime,delivered_datetime)>60 then order_id end)/cast(count(*) as float),2)*100,'%') as fake_pr
from orders o
inner join customers c
on o.customer_id=c.customer_id
inner join (select * from cities where has_express=1) s
on s.city_id=c.city_id
where delivery_type='express'
group by city_name order by late_orders desc;
/*
	4.in one year during sep-oct how sales increase only in fever & cold region wise
	*/

select region,
sum(case when delivered_datetime>='2025-09-01' and delivered_datetime<'2025-11-01' then unit_price*quantity end) as '2025 report',
sum(case when delivered_datetime>='2026-09-01' and delivered_datetime<'2026-11-01' then unit_price*quantity end) as '2026 report',
concat(cast(round((sum(case when delivered_datetime>='2026-09-01' and delivered_datetime<'2026-11-01' then unit_price*quantity end)-
sum(case when delivered_datetime>='2025-09-01' and delivered_datetime<'2025-11-01' then unit_price*quantity end))/
sum(case when delivered_datetime>='2025-09-01' and delivered_datetime<'2025-11-01' then unit_price*quantity end)*100,2) as float ),'%') as change
from orders o
inner join order_items oo
on o.order_id=oo.order_id
inner join products p
on p.product_id=oo.product_id
inner join customers c
on c.customer_id=o.customer_id
inner join cities s
on s.city_id=c.city_id
where item_status='Fulfilled' and p.category='Fever & Cold' and order_status='Delivered'
group by region;

/*
 5.lab bookings 50% increase and greater than 15 after aug 2026 due to fever
 */

with c6 as(
	select city_name,datepart(week,booking_datetime) as weeks,count(*) as count from 
	lab_tests t
	inner join lab_bookings b
	on b.test_id=t.test_id
	inner join phlebotomists p
	on p.phlebotomist_id=b.phlebotomist_id
	inner join cities c
	on c.city_id=p.city_id
	where 
	month(booking_datetime)>=8 and year(booking_datetime)>=2026
	and test_category='Fever Panel'
	group by city_name,datepart(week,booking_datetime)
),wow as(
select city_name,weeks,count,lag(count,1,0) over(partition by city_name order by weeks) as prev from c6
)select * from wow where (count-prev)/cast(count as decimal)>=0.5 and count>=15;

/* 6. are cod cancelled more often than upi or card order*/

select payment_mode,count(case when order_status='Cancelled' then 1 end) from orders group by payment_mode 

/*
	7.find customers who bought atleast 3 times diabetes tablets but not purchased in the month of october
*/
select customer_name,age_group from customers c
inner join orders o
on c.customer_id=o.customer_id
inner join order_items oo
on o.order_id=oo.order_id
inner join products p
on p.product_id=oo.product_id
where category='Diabetes'
group by customer_name,age_group
having count(*)>=3 and count(case when month(order_datetime)=10 then 1 end)=0;

/* 
8."During which hours of the day does Tata 1mg experience the highest and lowest average express delivery times in Pune?"
*/
select datepart(hour,order_datetime),avg(required_time) as avg_time from(
select delivered_datetime,order_datetime,datediff(minute,order_datetime,delivered_datetime) as required_time from orders o
inner join customers c
on c.customer_id=o.customer_id
inner join cities cc
on c.city_id=cc.city_id
where city_name='Pune' and delivery_type='Express' and delivered_datetime is not NULL)t
group by datepart(hour,order_datetime) order by avg_time


/*
9.find aov of each acquistion channel
*/

select acquisition_channel,avg(order_value) as aov from customers c
inner join orders o
on o.customer_id=c.customer_id
group by acquisition_channel
order by aov desc;

/*
 10.sort test based on more rescheduled or missed collection status
 */
select test_name,count(*) count from lab_bookings b
inner join lab_tests t
on b.test_id=t.test_id
where collection_status in ('Rescheduled','Missed')
group by test_name order  by count desc;



/*
	11.find the category wise sum of savings by customers through substituting between products
	*/

select p1.category,sum(o.quantity*(p1.selling_price-o.unit_price)) from order_items o
inner join products p
on p.product_id=o.product_id
inner join products p1
on o.substituted_from_product_id=p1.product_id
where item_status='Fulfilled'
group by p1.category;

/* 12.ranking phlebotomist upto 3 based on total test_done by them in each city
*/
select * from (
select *,dense_rank() over(partition by city_id order by tests_done desc) as ranking from(
select p.phlebotomist_id,p.city_id,count(*) as tests_done from phlebotomists p
inner join lab_bookings b
on p.phlebotomist_id=b.phlebotomist_id
where collection_status='Collected'
group by p.phlebotomist_id,p.city_id)t)t where ranking<=3;


/*
	13.find the sep-oct fever cold prodcuts which are out of stock and show them if atleast 5 are cancelled due to this issue city wise
	*/
with ccc as(
select city_name,product_name,count(*) as total_orders from (select * from order_items where item_status='Out of Stock') o
inner join orders oo
on o.order_id=oo.order_id
inner join products p
on p.product_id=o.product_id
inner join customers c
on c.customer_id=oo.customer_id
inner join cities cc
on c.city_id=cc.city_id
where month(order_datetime) in (9,10) and category='Fever & Cold'
group by city_name,product_name
having count(*)>=5
)
select * from ccc
order by total_orders desc,city_name,product_name


