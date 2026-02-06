/* AD-HOC REQUEST
You are responsible for the electricity bill payment product (sub_category = 'electricity').

In 2018, the Marketing team ran many promotions (promotion_id <> '0'),
but you want to know whether these promotions were effective.
*/
/* Task 1: Show the trend of the number of successful payment orders with promotion (promotion_order)
on a monthly basis and account for how much of the total number of successful paymnet transactions (promotion_rate)*/

SELECT MONTH(transaction_date) AS [month],
        COUNT(order_id) AS total_success_orders,
        COUNT(CASE WHEN promotion_id <> '0' THEN order_id END) AS number_promotion_orders,
        COUNT (CASE WHEN promotion_id <> '0' THEN order_id END) / CAST(COUNT(order_id) AS DECIMAL) AS promotion_rate
FROM payment_history_18 history18
JOIN product pro 
    ON history18.product_id = pro.product_number
WHERE message_id = 1 -- succesfull order
    AND sub_category = 'Electricity'
GROUP BY MONTH(transaction_date)
ORDER BY [month]

/*Task 2 : Out of the total number of successful paying customers enjoying the promotion, 
how many % of customers have incurred any other successful payment orders that are not promotional orders? */
WITH table_join AS
(
    SELECT customer_id, order_id, promotion_id, transaction_date,
            [type] = CASE WHEN promotion_id <> '0' THEN 'promotion' ELSE 'normal' END,
            row_number = ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY transaction_date ASC),
            previous_type = LAG (CASE WHEN promotion_id <> '0' THEN 'promotion' ELSE 'normal' END, 1) OVER (PARTITION BY customer_id ORDER BY transaction_date)
    FROM payment_history_18 history18
    JOIN product pro 
        ON history18.product_id = pro.product_number
    WHERE message_id = 1 -- succesfull order
        AND sub_category = 'Electricity'
)
-- table customer come from promotion 
, list_customer_promotion AS 
(
    SELECT DISTINCT customer_id
    FROM table_join 
    WHERE row_number = 1 AND [type] = 'promotion'
)
-- Measure the conversion rate of customers who participated in promotions and later made normal transactions
SELECT COUNT(DISTINCT table_join.customer_id) AS converted_customers,
        (SELECT COUNT(customer_id) FROM list_customer_promotion) AS total_promo_customers,
        CAST (COUNT(DISTINCT table_join.customer_id) AS DECIMAL) / (SELECT COUNT(customer_id) FROM list_customer_promotion) AS pct
FROM table_join 
JOIN list_customer_promotion AS list 
    ON table_join.customer_id = list.customer_id
WHERE [type] = 'normal' AND previous_type = 'promotion'