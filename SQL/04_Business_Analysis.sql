
#Check_month_date
SELECT
    year,
    month_number,
    month_name,
    COUNT(*) AS calendar_days
FROM supply-chain-intelligence-2026.supply_chain_analytics.dim_date
GROUP BY year,
    month_number,
    month_name
ORDER BY year,
    month_number;

#Weekdat_Weekend
SELECT day_type,
      COUNT(*) AS total_days
FROM supply-chain-intelligence-2026.supply_chain_analytics.dim_date
GROUP BY day_type;

#Check_Performance
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT order_item_id) AS total_order_items,
    COUNT(DISTINCT customer_id) AS total_customers,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(order_profit), 2) AS total_profit,
    ROUND(
        SAFE_DIVIDE(SUM(order_profit), SUM(sales)) * 100,
        2
    ) AS profit_margin_percentage,
    SUM(order_item_quantity) AS total_quantity_sold
FROM supply-chain-intelligence-2026.supply_chain_analytics.fact_orders;

#Monthly_Sales
SELECT
    FORMAT_DATE('%Y-%m', DATE(order_date)) AS sales_month,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(order_profit), 2) AS total_profit,
    ROUND(AVG(sales), 2) AS average_sales_per_order_item
FROM supply-chain-intelligence-2026.supply_chain_analytics.fact_orders
GROUP BY sales_month
ORDER BY sales_month;

#Sales_bymarket
SELECT
    market,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(order_profit), 2) AS total_profit
FROM supply-chain-intelligence-2026.supply_chain_analytics.fact_orders
GROUP BY market
ORDER BY total_sales DESC;

#Sales_byproduct
SELECT
    p.category_name,
    COUNT(DISTINCT f.order_id) AS total_orders,
    ROUND(SUM(f.sales), 2) AS total_sales,
    ROUND(SUM(f.order_profit), 2) AS total_profit
FROM supply-chain-intelligence-2026.supply_chain_analytics.fact_orders f
LEFT JOIN
supply-chain-intelligence-2026.supply_chain_analytics.dim_products p
ON f.order_item_quantity IS NOT NULL
GROUP BY p.category_name
ORDER BY total_sales DESC;

