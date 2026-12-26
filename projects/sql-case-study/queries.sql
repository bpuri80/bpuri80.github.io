-- Chinook music store: revenue & customer analysis
-- Database: SQLite build of the open Chinook sample (2021-2025, 412 invoices, 59 customers)

-- Q1. Revenue, orders and average order value by year, with year-over-year growth
WITH yearly AS (
    SELECT STRFTIME('%Y', InvoiceDate) AS year,
           COUNT(*)                    AS orders,
           ROUND(SUM(Total), 2)        AS revenue,
           ROUND(AVG(Total), 2)        AS avg_order_value
    FROM Invoice
    GROUP BY STRFTIME('%Y', InvoiceDate)
)
SELECT year, orders, revenue, avg_order_value,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY year))
             / LAG(revenue) OVER (ORDER BY year), 1) AS yoy_growth_pct
FROM yearly
ORDER BY year;

-- Q2. Top 10 countries by revenue, with share of total and cumulative share (Pareto)
WITH country AS (
    SELECT BillingCountry AS country,
           COUNT(DISTINCT CustomerId) AS customers,
           ROUND(SUM(Total), 2)       AS revenue
    FROM Invoice
    GROUP BY BillingCountry
)
SELECT country, customers, revenue,
       ROUND(100.0 * revenue / SUM(revenue) OVER (), 1)                                   AS pct_of_total,
       ROUND(100.0 * SUM(revenue) OVER (ORDER BY revenue DESC) / SUM(revenue) OVER (), 1) AS cumulative_pct
FROM country
ORDER BY revenue DESC
LIMIT 10;

-- Q3. Top 10 customers by lifetime value, with their rank and first/last purchase
SELECT c.CustomerId,
       c.FirstName || ' ' || c.LastName      AS customer,
       c.Country,
       COUNT(i.InvoiceId)                    AS orders,
       ROUND(SUM(i.Total), 2)                AS lifetime_value,
       SUBSTR(MIN(i.InvoiceDate), 1, 10)     AS first_purchase,
       SUBSTR(MAX(i.InvoiceDate), 1, 10)     AS last_purchase,
       RANK() OVER (ORDER BY SUM(i.Total) DESC) AS ltv_rank
FROM Customer c
JOIN Invoice i ON i.CustomerId = c.CustomerId
GROUP BY c.CustomerId
ORDER BY ltv_rank
LIMIT 10;

-- Q4. Customer value tiers using NTILE (quartiles): how concentrated is revenue?
WITH ltv AS (
    SELECT CustomerId, SUM(Total) AS lifetime_value
    FROM Invoice
    GROUP BY CustomerId
),
tiered AS (
    SELECT CustomerId, lifetime_value,
           NTILE(4) OVER (ORDER BY lifetime_value DESC) AS quartile
    FROM ltv
)
SELECT quartile,
       COUNT(*)                                              AS customers,
       ROUND(SUM(lifetime_value), 2)                         AS revenue,
       ROUND(100.0 * SUM(lifetime_value) / SUM(SUM(lifetime_value)) OVER (), 1) AS pct_of_revenue,
       ROUND(AVG(lifetime_value), 2)                         AS avg_ltv
FROM tiered
GROUP BY quartile
ORDER BY quartile;

-- Q5. Revenue by genre (join across 4 tables), with rank
SELECT g.Name                                      AS genre,
       COUNT(DISTINCT il.InvoiceId)                AS orders_containing,
       SUM(il.Quantity)                            AS tracks_sold,
       ROUND(SUM(il.UnitPrice * il.Quantity), 2)   AS revenue,
       ROUND(100.0 * SUM(il.UnitPrice * il.Quantity) / SUM(SUM(il.UnitPrice * il.Quantity)) OVER (), 1) AS pct_of_total
FROM InvoiceLine il
JOIN Track t ON t.TrackId = il.TrackId
JOIN Genre g ON g.GenreId = t.GenreId
GROUP BY g.GenreId
ORDER BY revenue DESC
LIMIT 8;

-- Q6. Top 10 artists by revenue
SELECT ar.Name                                     AS artist,
       COUNT(DISTINCT al.AlbumId)                  AS albums_sold,
       SUM(il.Quantity)                            AS tracks_sold,
       ROUND(SUM(il.UnitPrice * il.Quantity), 2)   AS revenue
FROM InvoiceLine il
JOIN Track  t  ON t.TrackId  = il.TrackId
JOIN Album  al ON al.AlbumId = t.AlbumId
JOIN Artist ar ON ar.ArtistId = al.ArtistId
GROUP BY ar.ArtistId
ORDER BY revenue DESC
LIMIT 10;

-- Q7. Sales rep performance: customers, revenue and revenue per customer
SELECT e.FirstName || ' ' || e.LastName AS sales_rep,
       COUNT(DISTINCT c.CustomerId)     AS customers,
       ROUND(SUM(i.Total), 2)           AS revenue,
       ROUND(SUM(i.Total) / COUNT(DISTINCT c.CustomerId), 2) AS revenue_per_customer
FROM Employee e
JOIN Customer c ON c.SupportRepId = e.EmployeeId
JOIN Invoice  i ON i.CustomerId   = c.CustomerId
GROUP BY e.EmployeeId
ORDER BY revenue DESC;

-- Q8. Repeat-purchase behaviour: how many customers bought in more than one year?
WITH customer_years AS (
    SELECT CustomerId, COUNT(DISTINCT STRFTIME('%Y', InvoiceDate)) AS active_years
    FROM Invoice
    GROUP BY CustomerId
)
SELECT active_years,
       COUNT(*) AS customers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_customers
FROM customer_years
GROUP BY active_years
ORDER BY active_years;

-- Q9. Cohort retention: of customers acquired in each year, what share bought again in later years?
WITH first_year AS (
    SELECT CustomerId, MIN(STRFTIME('%Y', InvoiceDate)) AS cohort
    FROM Invoice
    GROUP BY CustomerId
),
activity AS (
    SELECT DISTINCT CustomerId, STRFTIME('%Y', InvoiceDate) AS year
    FROM Invoice
)
SELECT f.cohort,
       COUNT(DISTINCT f.CustomerId)                                             AS cohort_size,
       COUNT(DISTINCT CASE WHEN a.year > f.cohort THEN f.CustomerId END)         AS returned_later,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN a.year > f.cohort THEN f.CustomerId END)
             / COUNT(DISTINCT f.CustomerId), 1)                                  AS pct_returned
FROM first_year f
JOIN activity a ON a.CustomerId = f.CustomerId
GROUP BY f.cohort
ORDER BY f.cohort;

-- Q10. At-risk customers: high lifetime value but no purchase in the last 12 months
WITH ref AS (SELECT DATE(MAX(InvoiceDate), '-12 months') AS cutoff FROM Invoice),
cust AS (
    SELECT c.CustomerId, c.FirstName || ' ' || c.LastName AS customer, c.Country,
           ROUND(SUM(i.Total), 2) AS lifetime_value,
           SUBSTR(MAX(i.InvoiceDate), 1, 10) AS last_purchase
    FROM Customer c JOIN Invoice i ON i.CustomerId = c.CustomerId
    GROUP BY c.CustomerId
)
SELECT customer, Country, lifetime_value, last_purchase
FROM cust, ref
WHERE last_purchase < ref.cutoff
ORDER BY lifetime_value DESC
LIMIT 10;
