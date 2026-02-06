-- RFM Analysis
-- Calculate RFM for customer of "electricity"
WITH table_rfm AS
(
    SELECT customer_id,
            recency = DATEDIFF(DAY, MAX(transaction_date), '2018-12-31'),
            frequency = COUNT(order_id),
            monetary = SUM(CAST(final_price AS BIGINT))
    FROM 
        (SELECT * FROM payment_history_17 UNION SELECT * FROM payment_history_18) AS history_table
        JOIN product pro 
            ON history_table.product_id = pro.product_number
    WHERE message_id = 1 AND sub_category = 'Electricity'
    GROUP BY customer_id 
),
-- Position following percentile 
table_rank AS
(
    SELECT *,
            PERCENT_RANK() OVER (ORDER BY recency ASC) AS recency_rank,
            PERCENT_RANK() OVER (ORDER BY frequency DESC) AS frequency_rank,
            PERCENT_RANK() OVER (ORDER BY monetary DESC) AS monetary_rank
    from table_rfm
),
-- Group into 4 tiers
table_tier AS
(
    SELECT *,
        CASE 
            WHEN recency_rank <= 0.25 THEN 1
            WHEN recency_rank <= 0.50 THEN 2
            WHEN recency_rank <= 0.75 THEN 3
            ELSE 4
        END AS r_tier,

        CASE 
            WHEN frequency_rank <= 0.25 THEN 1
            WHEN frequency_rank <= 0.50 THEN 2
            WHEN frequency_rank <= 0.75 THEN 3
            ELSE 4
        END AS f_tier,

        CASE 
            WHEN monetary_rank <= 0.25 THEN 1
            WHEN monetary_rank <= 0.50 THEN 2
            WHEN monetary_rank <= 0.75 THEN 3
            ELSE 4
        END AS m_tier
    FROM table_rank        
),
-- gather information 
table_score AS
(
    SELECT *, 
            CONCAT(r_tier, f_tier, m_tier) AS rfm_score
    FROM table_tier
),
-- Step 4: Customer segmentation based on RFM score combinations
table_segment AS
(
    SELECT *,
        CASE 
            WHEN rfm_score = '111' 
                    THEN 'Best Customers'        -- best customers: recent, frequent, high value

            WHEN rfm_score LIKE '[3-4][3-4][1-4]' 
                    THEN 'Lost Bad Customers'    -- lost customers with low value (low R & F)

            WHEN rfm_score LIKE '[3-4]2[1-4]' 
                    THEN 'Lost Customers'        -- customers starting to churn but still have some value

            WHEN rfm_score LIKE '2[1-4][1-4]' 
                    THEN 'Almost Lost'           -- customers at risk of leaving soon

            WHEN rfm_score LIKE '11[2-4]' 
                    THEN 'Loyal Customers'       -- very recent and frequent customers

            WHEN rfm_score LIKE '[1-2][1-3]1' 
                    THEN 'Big Spenders'          -- customers who spend a lot of money

            WHEN rfm_score LIKE '[1-2]4[1-4]' 
                    THEN 'New Customers'         -- new customers with low frequency

            WHEN rfm_score LIKE '[3-4]1[1-4]' 
                    THEN 'Hibernating'           -- inactive customers who were previously good

            WHEN rfm_score LIKE '1[1-2][2-3]' 
                    THEN 'Potential Loyalists'   -- customers with potential to become loyal

            ELSE 'Unknown'                    -- customers not classified in any group
        END AS segment
    FROM table_score
)
SELECT segment,
    COUNT(customer_id) AS number_customers
FROM table_segment
GROUP BY segment
ORDER BY number_customers DESC