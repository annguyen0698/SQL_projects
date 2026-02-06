-- WINDOW FUNCTION

/* Window Functions in SQL are a powerful tool that allow user to perform calculations 
on a set of rows (window) related to the current row in a query */

-- 1. Theory

-- 2. Practice

-- 2.1 Functions for ranking data rows: RANK(), DENSE_RANK(), ROW_NUMBER()

/* Exercise 1: Create a column that assigns a sequential number to the orders of each customer in 2017 */

SELECT TOP 2* 
FROM payment_history_17

SELECT TOP 1000 order_id, 
            customer_id, 
            transaction_date,
            ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY transaction_date ASC) AS row_number,
            RANK() OVER (PARTITION BY customer_id ORDER BY transaction_date ASC) AS rank, 
            DENSE_RANK () OVER (PARTITION BY customer_id ORDER BY transaction_date ASC) AS dense_rank
 FROM payment_history_17

 /* Exercise 2: Find the top 3 customer with the highest payment each month in 2017*/

 -- Step 1: Group by customer_id, month and get the total money 
WITH table_month AS 
(
    SELECT customer_id, 
            MONTH(transaction_date) AS [month],
            SUM(final_price) AS total_spending
    FROM payment_history_17 
    GROUP BY customer_id, MONTH(transaction_date)
),
-- Step 2: Rank 
    table_rank AS
(
    SELECT *,
            RANK() OVER (PARTITION BY [month] ORDER BY total_spending DESC) AS rank
    FROM table_month
)
-- Step 3: Find the top 3 
SELECT * 
FROM table_rank
WHERE rank < 4 
ORDER BY [month] ASC

-- 2.1 Calculation Functions: COUNT(), MIN(), MAX(), SUM(), AVG()
/* Exercise 3: Show how many transactions there were in each month of 2017, and how much money was earned? */

-- Using GROUPBY:
SELECT MONTH(transaction_date) AS [month],
        COUNT(order_id) AS number_orders,
        SUM(CAST (final_price AS BIGINT)) AS total_money
FROM payment_history_17 
GROUP BY MONTH(transaction_date)
ORDER BY [month]

-- Using Window Function: 
WITH table_month AS 
(
    SELECT customer_id, order_id, final_price, transaction_date, 
            MONTH(transaction_date) AS [month]
    FROM payment_history_17
)
SELECT DISTINCT [month],
        COUNT(order_id) OVER (PARTITION BY [month]) AS number_orders_month,
        SUM(CAST(final_price AS BIGINT)) OVER (PARTITION BY [month]) AS total_spending 
FROM table_month

/* Excercise 4: In each month of 2017 and 2018, how many successful orders did the product group category = "Shopping" have? Then calculate the proportion of each month in a year */ 

SELECT TOP 2 *
FROM payment_history_17

SELECT TOP 2 * 
FROM payment_history_18 

SELECT TOP 2* 
FROM product

WITH table_month AS 
(
    SELECT 
            YEAR(transaction_date) as YEAR,
            MONTH(transaction_date) AS [month],
            COUNT(order_id) AS number_orders
    FROM 
    (SELECT * FROM payment_history_17 UNION SELECT * FROM payment_history_18) AS history
    LEFT JOIN product as pro 
        ON history.product_id = pro.product_number
    WHERE pro.category = 'Shopping'
    GROUP BY YEAR (transaction_date), MONTH (transaction_date)
)
SELECT *,
    SUM(number_orders) OVER (PARTITION BY [year]) as total_year,
    CONCAT(
        CAST
        (
            100.0 * number_orders / SUM(number_orders) OVER (PARTITION BY [year])
            AS DECIMAL(10,2)
        ),'%'
          ) AS percentage
FROM table_month
ORDER BY [year], [month]

/* Excercise 5 : Revenue in 2017 for product "Billing".
Create a chart with information:
- The number of orders per month 
- The number of orders accumulated over each month */

SELECT TOP 2 * FROM payment_history_17
SELECT TOP 2 * FROM product

WITH table_month AS
(
    SELECT customer_id,
            order_id,
            YEAR(history17.transaction_date) * 100 + MONTH(history17.transaction_date) AS [time]
    FROM payment_history_17 AS history17
    LEFT JOIN product AS pro
        ON history17.product_id = pro.product_number
    WHERE category = 'billing'
),
table_orders AS 
(
    SELECT DISTINCT [time],
            COUNT (order_id) OVER (PARTITION BY [time]) AS number_orders
    FROM table_month
)
SELECT *,
        SUM (number_orders) OVER (ORDER BY [time] ASC) AS cummulative_orders
FROM table_orders