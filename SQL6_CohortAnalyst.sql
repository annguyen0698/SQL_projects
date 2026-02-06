/* COHORT ANALYSIS - ELECTRICITY BILLING (2017)

Business Context:
Electricity bill is the most popular product in the Billing group. 
We want to evaluate the quality of user acquisition in Jan 2017 by analyzing customer retention over time.

Goal:
Measure monthly retention rates to understand user behavior and the effectiveness of customer acquisition.
*/

WITH table_first_month AS
(
    SELECT customer_id, 
            order_id, 
            transaction_date,
            MIN(MONTH(transaction_date)) OVER (PARTITION BY customer_id) AS first_month
    FROM payment_history_17 history17
    JOIN product pro 
        ON history17.product_id = pro.product_number
    WHERE message_id = 1 -- succesfull order
        AND sub_category = 'Electricity'
),
table_month_gap AS
(
    SELECT *,
            MONTH(transaction_date) - first_month AS n_month_gap
    FROM table_first_month
),
table_retained AS 
(
    SELECT first_month,
        n_month_gap,
        COUNT(DISTINCT customer_id) AS retained_customers
    FROM table_month_gap 
    WHERE first_month = 1 
    GROUP BY first_month, n_month_gap
)
SELECT *,
        original_customers = MAX(retained_customers) OVER (),
        CAST(
            CAST(retained_customers AS DECIMAL(10,2)) 
            / MAX(retained_customers) OVER ()
        AS DECIMAL(10,2)) AS pct
FROM table_retained

-- Task 2 : Calculate cohort for all group of customer

WITH table_first_month AS
(
    SELECT customer_id, 
            order_id, 
            transaction_date,
            MIN(MONTH(transaction_date)) OVER (PARTITION BY customer_id) AS first_month
    FROM payment_history_17 history17
    JOIN product pro 
        ON history17.product_id = pro.product_number
    WHERE message_id = 1 -- succesfull order
        AND sub_category = 'Electricity'
),
table_month_gap AS
(
    SELECT *,
            MONTH(transaction_date) - first_month AS n_month_gap
    FROM table_first_month
),
table_retained AS 
(
    SELECT first_month,
        n_month_gap,
        COUNT(DISTINCT customer_id) AS retained_customers
    FROM table_month_gap 
    GROUP BY first_month, n_month_gap
),
table_retention AS
(
    SELECT *,
            original_customers = MAX(retained_customers) OVER (PARTITION BY first_month),
            CAST(
                CAST(retained_customers AS DECIMAL(10,2)) 
                / MAX(retained_customers) OVER (PARTITION BY first_month)
            AS DECIMAL(10,2)) AS pct
    FROM table_retained
)
-- PIVOT TABLE: 
SELECT first_month, original_customers,
      "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11"
FROM 
(
    SELECT first_month, n_month_gap, original_customers, pct 
    FROM table_retention
) AS source_table
PIVOT 
(
    SUM(pct) 
    FOR n_month_gap IN ("0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11")
) AS pivot_logic
ORDER BY first_month