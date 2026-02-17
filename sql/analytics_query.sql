-- 1. Top 10 Best Selling Products (By Revenue)
 

SELECT 
    dp.product_name,
    SUM(fs.sale_amount) AS total_revenue,
    SUM(fs.quantity) AS total_units
FROM fact_sales fs
JOIN dim_product dp 
    ON fs.product_id = dp.product_id
GROUP BY dp.product_name
ORDER BY total_revenue DESC
LIMIT 10;



-- 2. Revenue by Channel (Member vs Non-member)

SELECT 
    dc.channel_name,
    COUNT(DISTINCT fs.customer_id) AS unique_customers,
    SUM(fs.sale_amount) AS total_revenue
FROM fact_sales fs
JOIN dim_channel dc 
    ON fs.channel_id = dc.channel_id
GROUP BY dc.channel_name
ORDER BY total_revenue DESC;



-- 3. Monthly Revenue Trend

SELECT 
    DATE_TRUNC('month', fs.transaction_date) AS month,
    SUM(fs.sale_amount) AS monthly_revenue,
    SUM(fs.quantity) AS monthly_units
FROM fact_sales fs
GROUP BY DATE_TRUNC('month', fs.transaction_date)
ORDER BY month;



-- 4. Member Spending Behavior

SELECT 
    dm.member_tier,
    COUNT(DISTINCT fs.customer_id) AS total_members,
    AVG(fs.sale_amount) AS avg_spending_per_txn,
    SUM(fs.sale_amount) AS total_spending
FROM fact_sales fs
JOIN dim_member dm 
    ON fs.customer_id = dm.customer_id
GROUP BY dm.member_tier
ORDER BY total_spending DESC;