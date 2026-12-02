#Create_stg_orders
SELECT
    Order Id AS order_id,
    Order Item Id AS order_item_id,
    Order Customer Id AS customer_id,
    order date _DateOrders_ AS order_date,
    Order Status AS order_status,
    Market AS market,
    Order Region AS order_region,
    Order Country AS order_country,
    Order State AS order_state,
    Order City AS order_city,
    Sales AS sales,
    Sales per customer AS sales_per_customer,
    Benefit per order AS benefit_per_order,
    Order Profit Per Order AS order_profit,
    Order Item Quantity AS order_item_quantity,
    Order Item Discount AS order_item_discount,
    Order Item Total AS order_item_total
FROM supply-chain-intelligence-2026.supply_chain_raw.dataco_supply_chain_raw
WHERE Order Id IS NOT NULL
    AND Order Item Id IS NOT NULL;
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
    Product Card Id AS product_id,
    Product Category Id AS product_category_id,
    Category Id AS category_id,
    Category Name AS category_name,
    Department Id AS department_id,
    Department Name AS department_name,
    Product Name AS product_name,
    Product Price AS product_price,
    Product Description AS product_description,
    Product Status AS product_status
FROM supply-chain-intelligence-2026.supply_chain_raw.dataco_supply_chain_raw
WHERE Product Card Id IS NOT NULL;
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
    Customer Id AS customer_id,
    Customer Segment AS customer_segment,
    Customer City AS customer_city,
    Customer Country AS customer_country,
    Customer State AS customer_state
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
    Order Id AS order_id,
    Order Item Id AS order_item_id,
    Shipping Mode AS shipping_mode,
    Days for shipping _real_ AS actual_shipping_days,
    Days for shipment _scheduled_ AS scheduled_shipping_days,
    Delivery Status AS source_delivery_status,
    Late_delivery_risk AS late_delivery_risk,
    shipping date _DateOrders_ AS shipping_date,
    CASE
        WHEN Days for shipping _real_ IS NULL
          OR Days for shipment _scheduled_ IS NULL
            THEN 'Unknown'
        WHEN Days for shipping _real_ >
             Days for shipment _scheduled_
            THEN 'Late'
        ELSE 'On Time'
    END AS calculated_delivery_status
FROM supply-chain-intelligence-2026.supply_chain_raw.dataco_supply_chain_raw
WHERE Order Item Id IS NOT NULL;
#Validate
SELECT COUNT(*) AS total_records,
       COUNT(DISTINCT order_id) AS unique_orders,
       COUNT(DISTINCT order_item_id) AS unique_order_items,
    COUNTIF(actual_shipping_days IS NULL) AS missing_actual_days,
    COUNTIF(scheduled_shipping_days IS NULL) AS missing_scheduled_days
FROM supply-chain-intelligence-2026.supply_chain_staging.stg_shipping;


