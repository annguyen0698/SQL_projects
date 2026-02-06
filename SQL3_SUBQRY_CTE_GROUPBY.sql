-- 1. Retrieve all transaction information for transactions that were successfully completed in May 2017 and were paid using a credit card.

SELECT TOP 2 * FROM payment_history_17  -- 115,035 rows
SELECT TOP 2 * FROM table_message -- 15 rows
SELECT TOP 2 * FROM paying_method -- 5 rows

SELECT history17.customer_id, 
        history17.message_id, 
        message.description, 
        history17.payment_id,
        method.name
FROM payment_history_17 AS history17
LEFT JOIN table_message AS [message] 
    ON history17.message_id = message.message_id
LEFT JOIN paying_method AS method 
    ON  history17.payment_id = method.method_id --115.035 rows
WHERE method.name = 'credit card' AND message.description = 'Success' AND MONTH(history17.transaction_date) = 5 -- 820 rows 

-- ===================== HOW TO USE A SUBQUERY =====================
-- General syntax (subquery in SELECT):
--
-- SELECT 
--     column1,
--     (SELECT AGGREGATE(columnX)
--      FROM another_table
--      WHERE condition) AS alias_name
-- FROM main_table;
--
-- General syntax (subquery in WHERE):
--
-- SELECT *
-- FROM main_table
-- WHERE column IN (
--     SELECT column
--     FROM another_table
--     WHERE condition
-- );
--
-- Explanation:
-- 1. A subquery is a query inside another query.
-- 2. A subquery in SELECT must return AT MOST ONE ROW (but can have multiple columns).
-- 3. A subquery in WHERE can return multiple rows (e.g., used with IN).
-- 4. Subqueries are useful when the result of one query depends on another query.
-- ================================================================


-- 2: Retrieve all transactions from January 2017 and May 2018. 
--      Then join with the product table to find the product_group information for those transactions.

SELECT TOP 2 * FROM payment_history_17
SELECT TOP 2 * FROM payment_history_18 
SELECT TOP 2 * FROM product 

SELECT table_union.*,
        product.product_group
FROM (
    SELECT customer_id, order_id, product_id, transaction_date 
    FROM payment_history_17 
    WHERE MONTH(transaction_date) = 1
    UNION 
    SELECT customer_id, order_id, product_id, transaction_date
    FROM payment_history_18
    WHERE MONTH(transaction_date) = 5
) AS table_union 
LEFT JOIN product 
    ON table_union.product_id = product.product_number
 

-- 3. Subquery in WHERE
SELECT table_union.*,
        product.product_group
FROM (
    SELECT customer_id, order_id, product_id, transaction_date 
    FROM payment_history_17  
    WHERE MONTH(transaction_date) = 1
    UNION 
    SELECT customer_id, order_id, product_id, transaction_date
    FROM payment_history_18 
    WHERE MONTH(transaction_date) = 5
) AS table_union 
LEFT JOIN product 
    ON table_union.product_id = product.product_number
WHERE product_group = 'payment'
    AND customer_id NOT IN (SELECT DISTINCT customer_id FROM payment_history_17 WHERE MONTH(transaction_date) = 2)
    -- eleminate customre in payment_history_17 where transaction month is February

--4. Subquery in SELECT 
SELECT TOP 2 * FROM payment_history_17

SELECT customer_id, product_id, payment_id, final_price,
        (SELECT MAX(final_price)
        FROM payment_history_17 
        WHERE MONTH(transaction_date) = 1 ) AS max_price_2017, 
        (SELECT MAX(final_price)
        FROM payment_history_18
        WHERE MONTH(transaction_date) = 1) AS max_price_2018
FROM payment_history_17
WHERE MONTH(transaction_date) = 1 

-- ===================== HOW TO USE A CTE (Common Table Expression) =====================
-- General syntax:
--
-- WITH <CTE_name> AS (
--     SELECT ...
--     FROM ...
--     WHERE ...
-- )
-- SELECT ...
-- FROM <CTE_name>;
--
-- Explanation:
-- 1. "WITH <CTE_name> AS (...)" creates a temporary result set with a name.
-- 2. The query inside the parentheses ( ) defines what data the CTE contains.
-- 3. After the CTE is defined, you can use <CTE_name> in the main SELECT statement
--    just like a regular table.
-- 4. The CTE only exists for this single query and is not stored permanently.
-- ===============================================================================


-- Excercise 4: In 2017, how many successful transactions did each customer in each offline/online method have? 

SELECT TOP 2 * FROM payment_history_17 
SELECT TOP 2 * FROM product 

WITH table_join AS (
        SELECT customer_id, 
        order_id,
        transaction_date, 
        final_price,
        online_offline
        FROM payment_history_17 
        LEFT JOIN product  
        ON payment_history_17.product_id = product.product_number)
SELECT customer_id, 
        online_offline,
        COUNT(order_id) AS number_orders
FROM table_join
GROUP BY customer_id, online_offline
ORDER BY customer_id

/* Excercise 5: In 2017, show how many orders there were each month, 
the total amount of money, and how many customers 
(only count unsuccessful transactions).*/

-- Define which table we need 
SELECT TOP 2 * FROM payment_history_17 
SELECT TOP 2 * FROM product 
SELECT * FROM table_message

WITH table_month AS (
    SELECT 
        customer_id, 
        order_id, 
        transaction_date, 
        final_price,
        MONTH(transaction_date) AS [month]
    FROM payment_history_17 AS his_17
    LEFT JOIN table_message AS mess
        ON his_17.message_id = mess.message_id
    WHERE description <> 'success'
)

SELECT 
    [month],
    COUNT(order_id) AS number_orders,
    SUM(CAST(final_price AS BIGINT)) AS total_money, -- bigint
    COUNT(DISTINCT customer_id) AS number_customers -- distinct count
FROM table_month
GROUP BY [month];


/* Excercise 6: In 2017,how many successful transactions did each customer in each online/offline method have?*/

SELECT TOP 2 * FROM payment_history_17 
SELECT TOP 2 * FROM product

-- successful transaction - online/offline 
WITH table_join AS (
    SELECT 
        customer_id, 
        order_id, 
        transaction_date, 
        final_price, 
        online_offline
    FROM payment_history_17 AS his_17
    LEFT JOIN product AS pro
        ON his_17.product_id = pro.product_number
)

SELECT 
    customer_id, 
    online_offline,
    COUNT(order_id) AS number_orders
FROM table_join
GROUP BY customer_id, online_offline
ORDER BY customer_id;

/* Excercise 7: In 2017,how many successful orders did each product group have 
and the ratio of each group to the total product group*/
SELECT TOP 2 * FROM payment_history_17 
SELECT TOP 2 * FROM product
SELECT TOP 2 * FROM  table_message

WITH table_success AS (
    SELECT  customer_id, 
            order_id, 
            product_group
    FROM payment_history_17 AS his_17
    LEFT JOIN product AS pro
        ON his_17.product_id = pro.product_number
    LEFT JOIN table_message AS mess
        ON his_17.message_id = mess.message_id
    WHERE description = 'success'
),
table_group AS (
    SELECT 
        product_group,
        COUNT(order_id) AS number_orders
    FROM table_success
    GROUP BY product_group
),
table_total AS (
    SELECT *,
    (SELECT SUM(number_orders) FROM table_group ) AS total_orders
    FROM table_group 
)
SELECT *,
    CAST(CAST(number_orders AS DECIMAL)/ total_orders * 100 AS DECIMAL(10,2)) AS percentage
FROM table_total





