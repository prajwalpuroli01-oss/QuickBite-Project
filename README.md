# QuickBite Food Delivery Operations Analytics (SQL)

## Project Overview
This project analyzes order history, restaurant performance, customer behavior, and delivery fleet operations for **QuickBite**, a food delivery platform operating across major Indian cities (Delhi, Mumbai, Bengaluru, Hyderabad, and Chennai). Using MySQL, it answers **15 core business questions** and includes **6 data anomaly detection queries** to uncover data quality and referential integrity issues[cite: 2, 4, 5].

## Database Schema (Star Schema)
The database uses a Star Schema design with one central fact table and three dimension tables[cite: 3]:
- **`FACT_ORDERS`**: Central transaction table (`OrderID`, `CustomerID`, `RestaurantID`, `AgentID`, `Order_Date`, `Order_Amount`, `Delivery_Minutes`, `Rating`, `Payment_Mode`)[cite: 4]
- **`DIM_RESTAURANT`**: Partner restaurant profiles (`RestaurantID`, `Restaurant_Name`, `City`, `Cuisine_Type`, `Avg_Rating`, `Opening_Year`)[cite: 3]
- **`DIM_CUSTOMER`**: Customer details (`CustomerID`, `Customer_Name`, `City`, `Email`, `Phone`, `Member_Since`)[cite: 3]
- **`DIM_DELIVERY_AGENT`**: Fleet agent details (`AgentID`, `Agent_Name`, `City`, `Vehicle`, `Rating`)[cite: 3]

## Analysis Scope
### Business Analysis (Q1–Q15)
- **Geographic & Revenue Performance:** City-level orders/revenue, annual trends (2020–2023), and payment mode revenue shares[cite: 1, 2, 4, 5].
- **Restaurant & Cuisine Intelligence:** Top cuisines, restaurant revenue league table, peak order values, newly active 2023 partners, highest-rated restaurants per cuisine, and YoY growth leaders[cite: 1, 2, 4, 5].
- **Customer Behavior:** Top 10 customers by lifetime spend, high-value loyal customers (5+ orders & AOV > ₹600), and yearly breakdowns for top 5 active customers[cite: 1, 2, 4, 5].
- **Delivery Operations & Fleet Management:** Agent delivery counts/times, city-level SLA rankings, and fleet capacity per city[cite: 1, 2, 4, 5].

### Data Anomaly Detection (Q16–Q21)
- **A1:** Duplicate customer records sharing the same Name & Email[cite: 6]
- **A2:** Abnormal daily agent activity (>50 orders/day)[cite: 5, 6]
- **A3:** Outlier order amounts (>3x platform average)[cite: 5, 6]
- **A4:** Severe SLA breaches (`Delivery_Minutes` > 180)[cite: 5, 6]
- **A5:** Referential integrity violations (`Order_Date` earlier than `Member_Since`)[cite: 5, 6]
- **A6:** Orphan transactions linked to duplicate `CustomerID`s[cite: 6]

## Tools & SQL Concepts Used
- **Database:** MySQL[cite: 1]
- **Concepts:** `INNER`/`LEFT JOIN`, aggregations, `GROUP BY` / `HAVING`, window functions (`OVER()`), correlated subqueries (`>= ALL`), `CASE WHEN`, `GROUP_CONCAT`, and date functions[cite: 1].
