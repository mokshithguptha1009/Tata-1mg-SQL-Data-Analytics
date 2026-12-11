# Tata 1mg – SQL Data Analytics Project

## Project Overview

This project focuses on analyzing a simulated Tata 1mg e-commerce and healthcare dataset using Microsoft SQL Server (T-SQL).

The objective is to explore business data and answer practical analytical questions related to sales performance, customer purchasing behaviour, delivery operations, product availability and laboratory services.

## Database Structure

The database consists of nine relational tables:

- Cities
- Customers
- Products
- Orders
- Order_Items
- Lab_Tests
- Phlebotomists
- Lab_Bookings
- Consultations

The tables are connected through primary keys and foreign key relationships to represent real-world business relationships.

## Dataset

The dataset covers the period from January 2025 to October 2026.

Some of the major records include:
- 15 cities
- 5,000 customers
- 116 products
- 29,998 orders
- 64,736 order items

Additional records cover laboratory tests, bookings, phlebotomists and consultations.

## Business Problems Addressed

The project explores 13 analytical questions, including:

1. Monthly order performance, delivered orders, revenue and Average Order Value (AOV).
2. Top 10 cities based on order volume and market share.
3. Express delivery performance and delayed deliveries across cities.
4. Year-over-year sales growth for Fever & Cold products across regions.
5. Weekly growth in Fever Panel laboratory bookings.
6. Comparison of cancelled orders across payment methods.
7. Identification of repeat diabetes-product customers who did not purchase in October.
8. Average express delivery time by hour in Pune.
9. Average Order Value across customer acquisition channels.
10. Laboratory tests with the highest rescheduled or missed collections.
11. Customer savings through product substitutions.
12. Top-performing phlebotomists in each city.
13. City-wise identification of frequently out-of-stock Fever & Cold products.

## SQL Concepts Used

- DDL and DML
- Primary Keys and Foreign Keys
- Constraints
- INNER JOIN
- GROUP BY and HAVING
- Aggregate Functions
- Subqueries
- Common Table Expressions (CTEs)
- Window Functions
- DENSE_RANK()
- LAG()
- CASE Statements
- Conditional Aggregation
- Date and Time Functions
- Indexing

## Project Files

| File | Description |
|---|---|
| `tata1mgreport.sql` | Creates the database, tables, relationships, indexes and inserts the simulated dataset. |
| `project1.sql` | Contains 13 SQL queries addressing business and operational questions. |

## How to Run

1. Install Microsoft SQL Server and SQL Server Management Studio (SSMS).
2. Open `tata1mgreport.sql` in SSMS.
3. Execute the script to create and populate the database.
4. Open `project1.sql`.
5. Execute the analytical queries to explore the business questions and results.

**Important:** The setup script drops and recreates the database named `tata1mg_db` if it already exists. Back up any existing database with that name before running it.

## Disclaimer

This project uses simulated data for educational and analytical purposes. It is not affiliated with, endorsed by, or based on actual internal business data from Tata 1mg.

## Objective

To strengthen SQL querying and analytical thinking by translating business questions into structured database queries and extracting meaningful insights from relational data.
