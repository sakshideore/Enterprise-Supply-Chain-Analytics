
#TotalRows
  SELECT
    COUNT(*) AS total_rows
FROM supply-chain-intelligence-2026.supply_chain_raw.dataco_supply_chain_raw ;
#Unique duplicate
  SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT `Order Item Id`) AS unique_order_items,
    COUNT(*) - COUNT(DISTINCT `Order Item Id`) AS duplicate_order_items
FROM supply-chain-intelligence-2026.supply_chain_raw.dataco_supply_chain_raw ;
#01_Inspect_Raw_Schema
SELECT
    column_name,
    data_type,
    ordinal_position
FROM supply-chain-intelligence-2026.supply_chain_raw.INFORMATION_SCHEMA.COLUMNS
WHERE table_name = 'dataco_supply_chain_raw'
ORDER BY ordinal_position;

CREATE OR REPLACE TABLE
 `supply-chain-intelligence-2026.supply_chain_staging.stg_orders` AS
  
