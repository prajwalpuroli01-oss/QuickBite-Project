create database quickbite;
use quickbite;

-- Q1	Which cities recorded at least one order in 2022, and what were their total order counts and total revenue?

select r.City,
       count(o.OrderID) as Total_Orders,
       round(SUM(o.Order_Amount), 2) as Total_Revenue
from FACT_ORDERS o
inner join DIM_RESTAURANT r on o.RestaurantID = r.RestaurantID
where year(o.Order_Date) = 2022
group by r.City
order by Total_Revenue desc
;

/*

Q2	Which cuisine type generates the highest total revenue and order volume across the platform?
*/

select r.Cuisine_Type,
       count(o.OrderID) as Total_Orders,
       round(SUM(o.Order_Amount), 2) as Total_Revenue
from FACT_ORDERS o
inner join DIM_RESTAURANT r on o.RestaurantID = r.RestaurantID
group by r.Cuisine_Type
order by Total_Revenue desc, Total_Orders desc
limit 1
;

/*

Q3	What is each restaurant's total orders, total revenue, and average order value, ranked by total revenue?
*/
select r.RestaurantID, r.Restaurant_Name,
       count(o.OrderID) as Total_Orders,
       round(SUM(o.Order_Amount), 2) as Total_Revenue,
       round(avg(o.Order_Amount), 2) as Average_Order_Value
from DIM_RESTAURANT r
left join FACT_ORDERS o on r.RestaurantID = o.RestaurantID
group by r.RestaurantID, r.Restaurant_Name
order by Total_Revenue desc
;

/*

Q4	What is the highest single order amount ever recorded per restaurant, along with the restaurant name and cuisine type?
*/
select r.Restaurant_Name, r.Cuisine_Type,
       max(o.Order_Amount) as Highest_Order_Amount
from FACT_ORDERS o
inner join DIM_RESTAURANT r on o.RestaurantID = r.RestaurantID
group by r.RestaurantID, r.Restaurant_Name, r.Cuisine_Type
order by Highest_Order_Amount desc
;

/*

Q5	Who are the top 10 customers by lifetime spend, and what are their cities, total orders, and total amount spent?
*/
select c.CustomerID, c.Customer_Name, c.City,
       count(o.OrderID) as Total_Orders,
       round(sum(o.Order_Amount), 2) as Total_Spent
from DIM_CUSTOMER c
inner join FACT_ORDERS o on c.CustomerID = o.CustomerID
group by c.CustomerID, c.Customer_Name, c.City
order by Total_Spent desc
limit 10
;

/*

Q6	What is each delivery agent's total deliveries completed and average delivery time, ranked by total deliveries?
*/
select a.AgentID, a.Agent_Name, a.City,
       count(o.OrderID) as Total_Deliveries,
       round(avg(o.Delivery_Minutes), 2) as Average_Delivery_Minutes
from DIM_DELIVERY_AGENT a
left join FACT_ORDERS o on a.AgentID = o.AgentID
group by a.AgentID, a.Agent_Name, a.City
order by Total_Deliveries desc
;

/*

Q7	What is the average delivery time per city, ordered from fastest to slowest?
*/
select r.City,
       round(avg(o.Delivery_Minutes), 2) as Average_Delivery_Minutes
from FACT_ORDERS o
inner join DIM_RESTAURANT r on o.RestaurantID = r.RestaurantID
group by r.City
order by Average_Delivery_Minutes
;

/*

Q8	Which restaurants received orders in 2023 but had zero orders in 2022?
*/
select r.RestaurantID, r.Restaurant_Name, r.City, r.Cuisine_Type
from DIM_RESTAURANT r
inner join FACT_ORDERS o on r.RestaurantID = o.RestaurantID
group by r.RestaurantID, r.Restaurant_Name, r.City, r.Cuisine_Type
having sum(year(o.Order_Date) = 2023) > 0 and sum(year(o.Order_Date) = 2022) = 0
;

/*

Q9	Which customers placed more than 5 orders and maintained an average order value above ₹600?
*/
select c.CustomerID, c.Customer_Name, c.City,
       count(o.OrderID) as Total_Orders,
       round(avg(o.Order_Amount), 2) as Average_Order_Value
from DIM_CUSTOMER c
inner join FACT_ORDERS o on c.CustomerID = o.CustomerID
group by c.CustomerID, c.Customer_Name, c.City
having count(o.OrderID) > 5 and avg(o.Order_Amount) > 600
order by Average_Order_Value desc
;

/*

Q10	What are the total revenue, total orders, and average order value for each year from 2020 to 2023?
*/
select year(Order_Date) as Order_Year,
       count(OrderID) as Total_Orders,
       round(sum(Order_Amount), 2) as Total_Revenue,
       round(avg(Order_Amount), 2) as Average_Order_Value
from FACT_ORDERS
where year(Order_Date) between 2020 and 2023
group by year(Order_Date)
order by Order_Year
;

/*

Q11	For each cuisine type, which restaurant holds the highest average order rating, and what are its total orders?
*/
select r.Cuisine_Type, r.Restaurant_Name,
       round(avg(o.Rating), 2) as Average_Order_Rating,
       count(o.OrderID) as Total_Orders
from DIM_RESTAURANT r
inner join FACT_ORDERS o
    on r.RestaurantID = o.RestaurantID
group by r.Cuisine_Type, r.RestaurantID, r.Restaurant_Name
having avg(o.Rating) >= all (
    select avg(o2.Rating)
    from DIM_RESTAURANT r2
    inner join FACT_ORDERS o2
        on r2.RestaurantID = o2.RestaurantID
    where r2.Cuisine_Type = r.Cuisine_Type
    group by r2.RestaurantID)
order by r.Cuisine_Type
;

/*

Q12	What is the transaction count, total revenue, and percentage revenue share for each payment mode?
*/
select Payment_Mode,
       count(OrderID) as Transaction_Count,
       round(sum(Order_Amount), 2) as Total_Revenue,
       round(100 * SUM(Order_Amount) / SUM(SUM(Order_Amount)) over (),2) as Revenue_Share_Percentage
from FACT_ORDERS
group by  Payment_Mode
order by Total_Revenue desc
;

/*

Q13	Which restaurant achieved the highest percentage revenue growth from 2022 to 2023?
*/
select r.Restaurant_Name,

       sum(case when year(o.Order_Date) = 2022 then o.Order_Amount else 0 end) as Revenue_2022,
	   sum(case when year(o.Order_Date) = 2023 then o.Order_Amount else 0 end) as Revenue_2023,
	   round((sum(case when year(o.Order_Date) = 2023 then o.Order_Amount else 0 end)
               -
               sum(case when year(o.Order_Date) = 2022 then o.Order_Amount else 0 end))
           /
           sum(case when year(o.Order_Date) = 2022 then o.Order_Amount else 0 end)* 100,2) AS Revenue_Growth_Percentage
from DIM_RESTAURANT r
inner join FACT_ORDERS o
    on r.RestaurantID = o.RestaurantID
group by r.RestaurantID, r.Restaurant_Name
having Revenue_2022 > 0
order by Revenue_Growth_Percentage desc
limit 1
;

/*

Q14	For the 5 most active customers by total orders, what are their orders and revenue broken down by year (2020–2023)?
*/
select c.CustomerID, c.Customer_Name,
       year(o.Order_Date) as Order_Year,
       count(o.OrderID) as Total_Orders,
       round(sum(o.Order_Amount), 2) as Total_Revenue
from FACT_ORDERS o
inner join DIM_CUSTOMER c on o.CustomerID = c.CustomerID
inner join(
    select CustomerID
    from FACT_ORDERS
    group by CustomerID
    order by COUNT(OrderID) desc
    limit 5) as Top5
    on o.CustomerID = Top5.CustomerID
where year(o.Order_Date) between 2020 and 2023
group by c.CustomerID, c.Customer_Name, year(o.Order_Date)
order by c.CustomerID, Order_Year
;

/*

Q15	For each city, how many delivery agents are assigned, and what is the total orders delivered and average orders per agent?
*/
select a.City,
       count(distinct a.AgentID) as Assigned_Agents,
       count(o.OrderID) as Total_Orders_Delivered,
       round(count(o.OrderID) / count(distinct a.AgentID), 2) as Average_Orders_Per_Agent
from DIM_DELIVERY_AGENT a
left join FACT_ORDERS o on a.AgentID = o.AgentID
group by a.City
order by Total_Orders_Delivered desc
;

/*

Q16	Are there customers who share the same name and email address but have been assigned different CustomerIDs?
*/
select Customer_Name, Email,
       group_concat(CustomerID order by CustomerID) as Customer_IDs,
       count(*) as Duplicate_Count
from DIM_CUSTOMER
group by Customer_Name, Email
having count(*) > 1
;

/*

Q17	Did any delivery agent complete an unusually high number of orders (more than 50) on a single calendar day? Show the date and order count
*/
select a.AgentID, a.Agent_Name, o.Order_Date,
       count(o.OrderID) as Orders_Completed
from FACT_ORDERS o
inner join DIM_DELIVERY_AGENT a on o.AgentID = a.AgentID
group by a.AgentID, a.Agent_Name, o.Order_Date
having count(o.OrderID) > 50
order by Orders_Completed desc
;

/*

Q18	Which orders have an Order_Amount more than 3 times the platform-wide average order amount?
*/

select OrderID, CustomerID, RestaurantID, Order_Date, Order_Amount,
       round((select avg(Order_Amount) from FACT_ORDERS),2) as Platform_Average
from FACT_ORDERS
where Order_Amount > (select avg(Order_Amount) * 3
from FACT_ORDERS)
order by Order_Amount desc
;

/*

Q19	Which orders had a Delivery_Minutes value exceeding 180 minutes? Include the restaurant name, agent name, city, and delivery time.
*/

select o.OrderID, o.Order_Date, r.Restaurant_Name, a.Agent_Name, r.City, o.Delivery_Minutes
from FACT_ORDERS o
inner join DIM_RESTAURANT r on o.RestaurantID = r.RestaurantID
inner join DIM_DELIVERY_AGENT a on o.AgentID = a.AgentID
where o.Delivery_Minutes > 180
order by o.Delivery_Minutes desc
;

/*

Q20	Are there any orders in Fact_Orders where the Order_Date is earlier than the customer's Member_Since date?
*/

select o.OrderID, o.CustomerID, c.Customer_Name, o.Order_Date, c.Member_Since
from FACT_ORDERS o
inner join DIM_CUSTOMER c on o.CustomerID = c.CustomerID
where o.Order_Date < c.Member_Since
order by o.Order_Date
;

/*

Q21	List all orders placed by CustomerIDs identified as duplicates (same name and email as another customer), 
showing order details and both the original and duplicate CustomerIDs.
*/
select o.OrderID, o.Order_Date, c.CustomerID as Duplicate_CustomerID, d.Original_CustomerID, c.Customer_Name, c.Email, 
o.RestaurantID, o.AgentID, o.Order_Amount, o.Delivery_Minutes, o.Rating, o.Payment_Mode
from FACT_ORDERS o
inner join DIM_CUSTOMER c on o.CustomerID = c.CustomerID
inner join (
    select Customer_Name, Email,
           min(CustomerID) as Original_CustomerID
    from DIM_CUSTOMER
    group by Customer_Name, Email
    having count(CustomerID) > 1) d
    on c.Customer_Name = d.Customer_Name and c.Email = d.Email
where c.CustomerID <> d.Original_CustomerID
order by c.Customer_Name, d.Original_CustomerID, o.Order_Date
;

/*