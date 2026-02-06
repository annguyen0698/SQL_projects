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

