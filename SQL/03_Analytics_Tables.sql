#Create_fact_orders
CREATE OR REPLACE TABLE
supply-chain-intelligence-2026.supply_chain_analytics.fact_orders AS
SELECT
    order_item_id,
    order_id,
    customer_id,
    order_date,
    market,
    order_region,
    order_country,
    order_state,
    order_city,
    order_status,
    sales,
    sales_per_customer,
    benefit_per_order,
    order_profit,
    order_item_quantity,
    order_item_discount,
    order_item_total
FROM supply-chain-intelligence-2026.supply_chain_staging.stg_orders
WHERE order_id IS NOT NULL AND order_item_id IS NOT NULL;

#Create_fact_shipments
CREATE OR REPLACE TABLE 
  supply-chain-intelligence-2026.supply_chain_analytics.fact_shipments AS
SELECT
    order_item_id,
    order_id,
    shipping_mode,
    actual_shipping_days,
    scheduled_shipping_days,
    source_delivery_status,
    calculated_delivery_status,
    late_delivery_risk,
    shipping_date
FROM supply-chain-intelligence-2026.supply_chain_staging.stg_shipping
WHERE order_item_id IS NOT NULL;

#Create_dim_product
CREATE OR REPLACE TABLE
supply-chain-intelligence-2026.supply_chain_analytics.dim_products AS
SELECT
    product_id,
    product_category_id,
    category_id,
    category_name,
    department_id,
    department_name,
    product_name,
    product_price,
    product_description,
    product_status
FROM supply-chain-intelligence-2026.supply_chain_staging.stg_products
WHERE product_id IS NOT NULL
QUALIFY
    ROW_NUMBER() OVER (
        PARTITION BY product_id
        ORDER BY product_name
    ) = 1;

#Create_dim_customers
CREATE OR REPLACE TABLE
supply-chain-intelligence-2026.supply_chain_analytics.dim_customers AS
SELECT
    customer_id,
    customer_segment,
    customer_city,
    customer_country,
    customer_state
FROM supply-chain-intelligence-2026.supply_chain_staging.stg_customers
WHERE customer_id IS NOT NULL
QUALIFY
    ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY
            customer_segment,
            customer_country,
            customer_state,
            customer_city
    ) = 1;

#Create_dim_date
CREATE OR REPLACE TABLE
supply-chain-intelligence-2026.supply_chain_analytics.dim_date AS
WITH date_range AS (
    SELECT
        MIN(DATE(order_date)) AS start_date,
        MAX(DATE(order_date)) AS end_date
    FROM supply-chain-intelligence-2026.supply_chain_analytics.fact_orders
),
calendar AS (
    SELECT date_value
    FROM date_range,
    UNNEST(
        GENERATE_DATE_ARRAY(start_date, end_date)
    ) AS date_value
)
SELECT
    CAST(FORMAT_DATE('%Y%m%d', date_value) AS INT64) AS date_key,
    date_value AS full_date,
    EXTRACT(YEAR FROM date_value) AS year,
    EXTRACT(QUARTER FROM date_value) AS quarter,
    EXTRACT(MONTH FROM date_value) AS month_number,
    FORMAT_DATE('%B', date_value) AS month_name,
    EXTRACT(WEEK FROM date_value) AS week_number,
    EXTRACT(DAY FROM date_value) AS day_of_month,
    FORMAT_DATE('%A', date_value) AS day_name,
    CASE
        WHEN EXTRACT(DAYOFWEEK FROM date_value) IN (1, 7)
        THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type
FROM calendar;
