# Sales Analytics with SQL (PostgreSQL)

## Objective
Analyse sales data to answer:
- How do sales change by year?
- How does each product category perform against the previous year?
- What types of customers do we have?

## Dataset
From [Data With Baraa's SQL Data Analytics Project](https://github.com/DataWithBaraa/sql-data-analytics-project). I followed the project idea and ran it in PostgreSQL instead of SQL Server.

| Table | Description | Rows |
|---|---|---|
| gold.dim_customers | Customer details | 18,484 |
| gold.dim_products | Product details | 295 |
| gold.fact_sales | Sales records | 60,398 |

## SQL used
Joins, CTEs, window functions (`SUM OVER`, `LAG`), `CASE`, views.

## Key findings
- 2013 was the best year: 16.3M sales, about 56% of all dated sales.
- Data runs from 29 Dec 2010 to 28 Jan 2014, so 2010 and 2014 are not full years.
- Bikes made up about 94% of 2013 sales.
- Bike sales fell about 17% in 2012, then rose sharply in 2013.
- About 79% of customers are "New" (less than 12 months of purchase history); only about 9% are VIP.

## Recommendation
Focus on turning New customers into repeat customers.

## Files
- `sales_analysis.sql`: setup and analysis queries
