create database Pizzahut;

use pizzahut;
 
 create table orders(
 order_id int not null,
 order_date date not null,
 order_time time not null,
 primary key (order_id));
 
 create table order_details(
 order_details_id int not null,
 order_id int not null,
 pizza_id text not null,
 quantity int not null,
 primary key(order_details_id)
 );
 ----------------
 
 use pizzahut;
 
 select count(order_id) as 'total_orders'
 from orders;
 
 
 with cte as
 (select p.pizza_id, od.quantity*p.price as 'quantity_price'
 from order_details as od join pizzas as p
 on od.pizza_id=p.pizza_id)
  
 select round(sum(quantity_price),0) as 'total_revenue'
 from cte;
 
 
 select *
 from pizzas
 where price=(select max(price)as 'Highest_price'
 from pizzas);
 
 select p.size, count(p.size) as 'Most_ordered_pizza'
 from order_details as od join pizzas as p
 on od.pizza_id = p.pizza_id
 group by p.size
 order by most_ordered_pizza desc
 limit 1;
 
 
 select pt.pizza_type_id,
 sum(od.quantity) as 'Total_quantity'
 from pizzas as p join order_details as od
 on p.pizza_id=od.pizza_id
 join pizza_types as pt
 on pt.pizza_type_id = p.pizza_type_id
 group by pt.pizza_type_id
 order by Total_quantity desc
 limit 5;
 
 use pizzahut;
 
 select pt.category, sum(quantity) as 'Total_quantity'
 from pizza_types as pt left join pizzas as p
 on pt.pizza_type_id =p.pizza_type_id
 join order_details as od
 on p.pizza_id = od.pizza_id
 group by pt.category;
 
 
 
select hour(order_time) as 'Time_of_order',
count(order_id) as 'Number_of_orders'
from orders
group by hour(order_time);


select category, count(name) as 'Distribution_of_pizzas'
from pizza_types
group by category;

with cte as 
(select o.order_date,
sum(od.quantity) as 'Total_quantity'
from orders as o join order_details as od
on o.order_id = od.order_id
group by o.order_date)

select round(avg(Total_quantity),0) as 'Average_quantity'
from cte;


select pt.name,
sum(od.quantity*p.price) as 'Revenue'
from pizzas as p join pizza_types as pt
on p.pizza_type_id = pt.pizza_type_id
join order_details as od
on p.pizza_id = od.pizza_id
group by pt.name
order by Revenue desc
limit 3;


select
   pt.category,
    round(sum(od.quantity*p.price)/
			(select round(sum(od.quantity*p.price)) as 'total_revenue'
       from order_details as od join pizzas as p
       on od.pizza_id=p.pizza_id)*100,2) as 'revenue_precentage'
from pizza_types as pt join pizzas as p 
on pt.pizza_type_id=p.pizza_type_id
join order_details as od
on od.pizza_id=p.pizza_id
group by pt.category
order by revenue_precentage desc;


with cte as
(select o.order_date,
sum(od.quantity*p.price) as 'Revenue'
from orders as o join order_details as od
on o.order_id=od.order_id
join pizzas as p
on p.pizza_id = od.pizza_id
group by o.order_date)

select order_date,
round(Revenue,2) as 'sales_revenue',
round(sum(revenue) over(order by order_date),2) as 'cumulative_revenue'
from cte;



with cte as (
  select 
       category,
       name,
       revenue,
       rank() over (partition by category order by revenue desc) as 'rnk'
   from(
   select
       pt.category,
       pt.name,
       sum(od.quantity*p.price) as ' revenue'
       from pizza_types as pt join pizzas as p
       on pt.pizza_type_id = p.pizza_type_id
       join order_details as od
       on od.pizza_id = p.pizza_id
       group by pt.category,pt.name) as raank)
       
select 
   category,
   name,
   revenue
from cte
where rnk =1 or rnk=2 or rnk=3;