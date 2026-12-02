#Create_stg_orders
SELECT
    Order Id` AS order_id,
    Order Item Id` AS order_item_id,
    Order Customer Id` AS customer_id,
    order date _DateOrders_` AS order_date,
    Order Status` AS order_status,
    Market AS market,
    Order Region` AS order_region,
    Order Country` AS order_country,
    Order State` AS order_state,
    Order City` AS order_city,
    Sales` AS sales,
    Sales per customer` AS sales_per_customer,
    Benefit per order` AS benefit_per_order,
    Order Profit Per Order` AS order_profit,
    Order Item Quantity` AS order_item_quantity,
    Order Item Discount` AS order_item_discount,
    Order Item Total` AS order_item_total
FROM supply-chain-intelligence-2026.supply_chain_raw.dataco_supply_chain_raw
WHERE Order Id` IS NOT NULL
    AND Order Item Id` IS NOT NULL;
#Validate
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(DISTINCT order_item_id) AS unique_order_items,
    COUNTIF(sales IS NULL) AS missing_sales
FROM supply-chain-intelligence-2026.supply_chain_staging.stg_orders;

#Create_stg_products
CREATE OR REPLACE TABLE
supply-chain-intelligence-2026.supply_chain_staging.stg_products AS
SELECT DISTINCT
    Product Card Id` AS product_id,
    Product Category Id` AS product_category_id,
    Category Id` AS category_id,
    Category Name` AS category_name,
    Department Id` AS department_id,
    Department Name` AS department_name,
    Product Name` AS product_name,
    Product Price` AS product_price,
    Product Description` AS product_description,
    Product Status` AS product_status
FROM supply-chain-intelligence-2026.supply_chain_raw.dataco_supply_chain_raw`
WHERE Product Card Id` IS NOT NULL;
#Validate
SELECT
    COUNT(*) AS total_product_records,
    COUNT(DISTINCT product_id) AS unique_products,
    COUNTIF(product_name IS NULL) AS missing_product_names,
    COUNTIF(product_price IS NULL) AS missing_product_prices
FROM supply-chain-intelligence-2026.supply_chain_staging.stg_products;

#Create_stg_products
CREATE OR REPLACE TABLE
supply-chain-intelligence-2026.supply_chain_staging.stg_customers AS
SELECT DISTINCT
    Customer Id` AS customer_id,
    Customer Segment` AS customer_segment,
    Customer City` AS customer_city,
    Customer Country` AS customer_country,
    Customer State` AS customer_state
FROM supply-chain-intelligence-2026.supply_chain_raw.dataco_supply_chain_raw
WHERE Customer Id IS NOT NULL;
#Validate
SELECT
    COUNT(*) AS total_customer_records,
    COUNT(DISTINCT customer_id) AS unique_customers,
    COUNTIF(customer_segment IS NULL) AS missing_segments,
    COUNTIF(customer_city IS NULL) AS missing_cities,
    COUNTIF(customer_country IS NULL) AS missing_countries
FROM supply-chain-intelligence-2026.supply_chain_staging.stg_customers;

#Create_stg_shipping
CREATE OR REPLACE TABLE
supply-chain-intelligence-2026.supply_chain_staging.stg_shipping AS
SELECT
    Order Id` AS order_id,
    Order Item Id` AS order_item_id,
    Shipping Mode` AS shipping_mode,
    Days for shipping _real_` AS actual_shipping_days,
    Days for shipment _scheduled_` AS scheduled_shipping_days,
    Delivery Status` AS source_delivery_status,
    Late_delivery_risk` AS late_delivery_risk,
    shipping date _DateOrders_` AS shipping_date,
    CASE
        WHEN Days for shipping _real_` IS NULL
          OR Days for shipment _scheduled_` IS NULL
            THEN 'Unknown'
        WHEN Days for shipping _real_` >
             Days for shipment _scheduled_`
            THEN 'Late'
        ELSE 'On Time'
    END AS calculated_delivery_status
FROM supply-chain-intelligence-2026.supply_chain_raw.dataco_supply_chain_raw
WHERE Order Item Id` IS NOT NULL;
#Validate
SELECT COUNT(*) AS total_records,
       COUNT(DISTINCT order_id) AS unique_orders,
       COUNT(DISTINCT order_item_id) AS unique_order_items,
    COUNTIF(actual_shipping_days IS NULL) AS missing_actual_days,
    COUNTIF(scheduled_shipping_days IS NULL) AS missing_scheduled_days
FROM supply-chain-intelligence-2026.supply_chain_staging.stg_shipping;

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
FROM supply-chain-intelligence-2026.supply_chain_staging.stg_orders`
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
FROM supply-chain-intelligence-2026.supply_chain_staging.stg_products`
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




