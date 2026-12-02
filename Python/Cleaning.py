import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
from google.colab import files

uploaded = files.upload()
file_name = next(iter(uploaded))
df = pd.read_csv(
    file_name,
    encoding="latin-1"
)
print("Rows and columns:", df.shape)

print("\nFirst five records:")
display(df.head())

print("\nDataset information:")
df.info()

print("\nColumn names:")
print(df.columns.tolist())

# Missing values
missing_values = df.isnull().sum()

print("Missing values by column:")
display(
    missing_values[missing_values > 0]
    .sort_values(ascending=False))

# Duplicate records
print("Duplicate rows:", df.duplicated().sum())
# Unique order IDs
print("Unique orders:", df["Order Id"].nunique())
# Unique order items
print("Unique order items:", df["Order Item Id"].nunique())
# Unique customers
print("Unique customers:", df["Customer Id"].nunique())
# Keep a backup of the original data
df_clean = df.copy()
# Remove extra spaces from column names
df_clean.columns = df_clean.columns.str.strip()
before_rows = len(df_clean)
df_clean = df_clean.drop_duplicates()
after_rows = len(df_clean)
print("Rows before cleaning:", before_rows)
print("Rows after cleaning:", after_rows)
print("Duplicate rows removed:", before_rows - after_rows)
print("Negative sales:", (df_clean["Sales"] < 0).sum())
print("Invalid quantities:",
      (df_clean["Order Item Quantity"] <= 0).sum())
print("Negative discounts:",
      (df_clean["Order Item Discount"] < 0).sum())
print("Negative shipping days:",
      (df_clean["Days for shipping (real)"] < 0).sum())

# Actual versus scheduled shipping difference
df_clean["Shipping_Delay_Days"] = (
    df_clean["Days for shipping (real)"]
    - df_clean["Days for shipment (scheduled)"])

# Delivery classification
df_clean["Calculated_Delivery_Status"] = np.where(
    df_clean["Shipping_Delay_Days"] > 0,
    "Late",
    "On Time")

# Extract date 
df_clean["Order_Month"] = (
    df_clean["order date (DateOrders)"].dt.month)

df_clean["Order_Year"] = (
    df_clean["order date (DateOrders)"].dt.year)

df_clean["Order_Day_Name"] = (
    df_clean["order date (DateOrders)"].dt.day_name())

display(
    df_clean[
        [ "Order Id",
          "Shipping_Delay_Days",
          "Calculated_Delivery_Status",
           "Order_Month",
           "Order_Year",
          "Order_Day_Name" ]
    ].head())
utput_file = "supply_chain_cleaned.csv"

df_clean.to_csv(
    output_file,
    index=False
)
print("Cleaned dataset saved:", output_file)
