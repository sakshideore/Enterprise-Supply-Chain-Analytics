print("Total Rows:", df.shape[0])
print("Total Columns:", df.shape[1])
print(df.columns.tolist())
df.info()

missing = pd.DataFrame({
    "Missing_Count": df.isnull().sum(),
    "Missing_Percentage": (df.isnull().mean() * 100).round(2)})
display(
    missing[missing["Missing_Count"] > 0]
    .sort_values("Missing_Percentage", ascending=False)
)
print("Exact duplicate rows:", df.duplicated().sum())
print(
    "Duplicate Order Item IDs:",
    df["Order Item Id"].duplicated().sum())
print("Negative Sales:", (df["Sales"] < 0).sum())
print("Zero Sales:", (df["Sales"] == 0).sum())
print("Zero or Negative Quantities:",
      (df["Order Item Quantity"] <= 0).sum())
print("Negative Actual Shipping Days:",
      (df["Days for shipping (real)"] < 0).sum())

print("Negative Scheduled Shipping Days:",
      (df["Days for shipment (scheduled)"] < 0).sum())
print("Missing Order IDs:", df["Order Id"].isnull().sum())
print("Missing Order Item IDs:", df["Order Item Id"].isnull().sum())
print("Missing Product IDs:", df["Product Card Id"].isnull().sum())
df["order date (DateOrders)"] = pd.to_datetime(
    df["order date (DateOrders)"], errors="coerce"
)

print("Earliest Order Date:",
      df["order date (DateOrders)"].min())

print("Latest Order Date:",
      df["order date (DateOrders)"].max())
df_clean = df.copy()

print("Original rows:", len(df))
print("Working copy rows:", len(df_clean))

total_orders = df_clean["Order Id"].nunique()
total_order_items = df_clean["Order Item Id"].nunique()
total_customers = df_clean["Customer Id"].nunique()

total_sales = df_clean["Sales"].sum()
total_profit = df_clean["Order Profit Per Order"].sum()

profit_margin = (total_profit / total_sales) * 100

print("Total Orders:", total_orders)
print("Total Order Items:", total_order_items)
print("Total Customers:", total_customers)
print("Total Sales:", round(total_sales, 2))
print("Total Profit:", round(total_profit, 2))
print("Profit Margin:", round(profit_margin, 2), "%")

market_analysis = (
    df_clean.groupby("Market")
    .agg(
        Total_Sales=("Sales", "sum"),
        Total_Profit=("Order Profit Per Order", "sum"),
        Total_Orders=("Order Id", "nunique") )
    .reset_index())
market_analysis = market_analysis.sort_values(
    by="Total_Sales", ascending=False)
display(market_analysis)

category_analysis = (
    df_clean.groupby("Category Name")
    .agg(
        Total_Sales=("Sales", "sum"),
        Total_Profit=("Order Profit Per Order", "sum"),
        Total_Quantity=("Order Item Quantity", "sum"),
        Total_Orders=("Order Id", "nunique"))
    .reset_index())
category_analysis = category_analysis.sort_values(
    by="Total_Sales", ascending=False)
display(category_analysis.head(10))

df_clean["Order_Month"] = (
    df_clean["order date (DateOrders)"].dt.to_period("M"))
monthly_sales = (
    df_clean.groupby("Order_Month")
    .agg(
        Total_Sales=("Sales", "sum"),
        Total_Orders=("Order Id", "nunique"),
        Total_Quantity=("Order Item Quantity", "sum"))
    .reset_index())
monthly_sales["Order_Month"] = (
    monthly_sales["Order_Month"].astype(str))
display(monthly_sales)

import matplotlib.pyplot as plt
plt.figure(figsize=(14, 6))
plt.plot(
    monthly_sales["Order_Month"],
    monthly_sales["Total_Sales"],
    marker="o")
plt.title("Monthly Sales Trend")
plt.xlabel("Month")
plt.ylabel("Total Sales")
plt.xticks(rotation=45)
plt.grid(True)
plt.tight_layout()
plt.show()

top_regions = region_analysis.head(10)
plt.figure(figsize=(12, 6))
plt.bar(
    top_regions["Order Region"],
    top_regions["Total_Sales"])
plt.title("Top 10 Regions by Sales")
plt.xlabel("Order Region")
plt.ylabel("Total Sales")
plt.xticks(rotation=45, ha="right")
plt.tight_layout()
plt.show()

status_counts = df_clean["Calculated_Delivery_Status"].value_counts()
plt.figure(figsize=(8, 5))
plt.bar(status_counts.index, status_counts.values)
plt.title("Delivery Status Distribution")
plt.xlabel("Delivery Status")
plt.ylabel("Number of Order Items")
plt.tight_layout()
plt.show()

top_categories = product_analysis.head(10)
plt.figure(figsize=(12, 6))
plt.bar(
    top_categories["Category Name"],
    top_categories["Total_Sales"])
plt.title("Top 10 Product Categories by Sales")
plt.xlabel("Product Category")
plt.ylabel("Total Sales")
plt.xticks(rotation=45, ha="right")
plt.tight_layout()
plt.show()

