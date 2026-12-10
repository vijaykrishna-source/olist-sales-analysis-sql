# Olist E-Commerce Sales Analysis Using SQL and Python

Analysis of a Brazilian e-commerce dataset using SQL to answer business questions about sales, customers, delivery, and reviews.

## Objective
Find out which product categories, regions, and delivery patterns drive revenue and customer satisfaction, using only SQL queries on a multi-table database.

## Dataset
- Source: Olist Brazilian E-Commerce Public Dataset (Kaggle)
- Link: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
- Contents: orders, order items, payments, customers, products, sellers, and reviews (several linked tables)
- The raw CSV files and the database are not stored in this repository. Follow the steps in How to Run to download and load the data.

## Tools
- SQL (SQLite)
- Python (pandas, kagglehub) to download the data and load the CSV files into the database
- DB Browser for SQLite to run the queries
- Git and GitHub

## Project Structure
```
olist-sales-analysis-sql/
├── README.md
├── .gitignore
├── python/
│   ├── download_data.py
│   └── load_data.py
└── sql/
    └── 03_analysis_queries.sql
```

## Business Questions
1. What is the total revenue, number of orders, and average order value?
2. How does monthly revenue change over time? (window function: LAG)
3. Which 10 product categories earn the most revenue? (joins, aggregation)
4. Which states have the most customers and the highest revenue?
5. Which payment methods are used most, and what is the average payment value for each?
6. How many customers placed more than one order? (subquery)
7. What is the average delivery time, and how many orders arrived late? (CASE statement)
8. How do review scores relate to late deliveries?
9. Who are the top 10 sellers by revenue, and how does each rank within their state? (RANK window function)
10. Which customers have the highest total spend? (CTE)

## SQL Concepts Used
JOIN, LEFT JOIN, GROUP BY, HAVING, CASE statements, subqueries, CTEs, window functions (RANK, LAG, SUM OVER), date functions, aggregate functions

## Key Findings
All figures use delivered orders only. Revenue is the sum of item prices in Brazilian reais (R$), with freight excluded.

- **Orders and revenue:** 96,478 delivered orders generated R$13,221,498 in revenue, with an average order value of R$137.04.
- **Top categories by revenue:** health_beauty (R$1.23 million), watches_gifts (R$1.17 million), and bed_bath_table (R$1.02 million).
- **Price per item:** watches_gifts ranks second in revenue with only 5,859 items sold, while bed_bath_table sold the most items (10,953) but ranks third. Watches and gifts earn more per item.
- **Geography:** Sao Paulo (SP) is the largest market with 39,156 customers and R$5.07 million in revenue, about 38% of the total. SP, RJ, and MG together account for about 63% of revenue.
- **Delivery:** 8.11% of 96,470 delivered orders arrived after the estimated date. Average delivery time was 12.6 days.
- **Customer satisfaction:** Late orders had an average review score of 2.57, compared with 4.29 for on-time orders.

## Data Quality Notes
- 96,478 orders are marked delivered, but 8 of them have no delivery date, so the delivery analysis uses 96,470 orders.
- Some orders have no review and a few have more than one, so review counts differ slightly from order counts.
- Repeat customers are counted with `customer_unique_id`, because `customer_id` changes with every order.
- Late delivery is linked to low review scores, but this analysis does not prove it is the only cause.

## How to Run
1. Install the libraries: `python -m pip install kagglehub pandas`
2. Run `python/download_data.py` to download the dataset from Kaggle. It prints the folder where the CSV files are saved.
3. Put that folder path in `python/load_data.py`, then run it. It creates `olist.db` with one table per CSV file.
4. Open `olist.db` in DB Browser for SQLite and run the queries from `sql/03_analysis_queries.sql` one at a time in the Execute SQL tab.

## Author
**Vijay Krishna Chimata**

- MCA graduate | Python, SQL, Advanced Excel
- LinkedIn: in.linkedin.com/in/vijay-krishna-chimata
- GitHub: github.com/vijaykrishna-source
