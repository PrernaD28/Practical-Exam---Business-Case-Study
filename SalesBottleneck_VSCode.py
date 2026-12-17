# =============================================================================
# Project Title: Unlocking Revenue: Identifying Bottlenecks in Regional Sales Pipeline
# File Name    : SalesBottleneck_VSCode.py
# Environment  : VS Code (Python 3 + pandas + sqlite3)
# Dataset      : RegionalSales2025.csv (place in the same folder as this script)
# Description  : Reads RegionalSales2025.csv, executes all 7 SQL analysis queries
#                using SQLite right inside VS Code (no MySQL password or
#                LOCAL INFILE errors!), prints clean results, and saves each
#                query output to a CSV file in an `outputs/` folder.
# =============================================================================

import os
import sqlite3
import pandas as pd

# -----------------------------------------------------------------------------
# STEP 1: LOAD CSV & CREATE IN-MEMORY SQL DATABASE
# -----------------------------------------------------------------------------
csv_path = "RegionalSales2025.csv"
output_dir = "outputs"
os.makedirs(output_dir, exist_ok=True)

print("Loading dataset from:", csv_path)
df = pd.read_csv(csv_path)
print("Total rows loaded:", len(df))

# Create a local SQLite database in memory and load the DataFrame as a SQL table
conn = sqlite3.connect(":memory:")
df.to_sql("regional_sales_2025", conn, index=False, if_exists="replace")


# Helper function to run a SQL query, print top rows, and export to CSV
def run_and_save_query(title, sql_query, output_filename):
    print("\n" + "=" * 75)
    print(title)
    print("=" * 75)
    result_df = pd.read_sql_query(sql_query, conn)
    print(result_df.head(10).to_string(index=False))
    if len(result_df) > 10:
        print("... showing first 10 of", len(result_df), "rows.")
    out_path = os.path.join(output_dir, output_filename)
    result_df.to_csv(out_path, index=False)
    print("Saved CSV:", out_path)
    return result_df


# -----------------------------------------------------------------------------
# QUERY 1: Monthly Trend of Sales Across All Regions
# -----------------------------------------------------------------------------
q1_sql = """
SELECT
    strftime('%Y-%m', regional_sales_2025.Date) AS SalesMonth,
    regional_sales_2025.Region AS Region,
    COUNT(*) AS TotalOrders,
    SUM(regional_sales_2025.TotalAmount) AS GrossSales,
    SUM(
        CASE
            WHEN regional_sales_2025.OrderStatus = 'Completed'
                THEN regional_sales_2025.TotalAmount
            ELSE 0
        END
    ) AS CompletedSales
FROM regional_sales_2025
GROUP BY
    strftime('%Y-%m', regional_sales_2025.Date),
    regional_sales_2025.Region
ORDER BY
    SalesMonth ASC,
    regional_sales_2025.Region ASC;
"""
run_and_save_query(
    "QUERY 1: Monthly Trend of Sales Across All Regions",
    q1_sql,
    "q1_monthly_region_sales.csv",
)

# -----------------------------------------------------------------------------
# QUERY 2: Percentage of Canceled and Returned Orders Per Region
# -----------------------------------------------------------------------------
q2_sql = """
SELECT
    regional_sales_2025.Region AS Region,
    COUNT(*) AS TotalOrders,
    SUM(CASE WHEN regional_sales_2025.OrderStatus = 'Cancelled' THEN 1 ELSE 0 END) AS CancelledOrders,
    ROUND(
        SUM(CASE WHEN regional_sales_2025.OrderStatus = 'Cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS CancelledPercentage,
    SUM(CASE WHEN regional_sales_2025.OrderStatus = 'Returned' THEN 1 ELSE 0 END) AS ReturnedOrders,
    ROUND(
        SUM(CASE WHEN regional_sales_2025.OrderStatus = 'Returned' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS ReturnedPercentage
FROM regional_sales_2025
GROUP BY regional_sales_2025.Region
ORDER BY CancelledPercentage DESC, ReturnedPercentage DESC;
"""
run_and_save_query(
    "QUERY 2: Percentage of Canceled and Returned Orders Per Region",
    q2_sql,
    "q2_region_cancel_return_pct.csv",
)

# -----------------------------------------------------------------------------
# QUERY 3A: Top 3 Regions with Most Revenue Loss (Cancelled / Returned)
# -----------------------------------------------------------------------------
q3a_sql = """
SELECT
    regional_sales_2025.Region AS Region,
    COUNT(*) AS AffectedOrders,
    SUM(regional_sales_2025.TotalAmount) AS RevenueLoss
FROM regional_sales_2025
WHERE regional_sales_2025.OrderStatus IN ('Cancelled', 'Returned')
GROUP BY regional_sales_2025.Region
ORDER BY RevenueLoss DESC
LIMIT 3;
"""
run_and_save_query(
    "QUERY 3A: Top 3 Regions with Most Revenue Loss",
    q3a_sql,
    "q3a_top3_loss_regions.csv",
)

# -----------------------------------------------------------------------------
# QUERY 3B: Top 3 Products with Most Revenue Loss (Cancelled / Returned)
# -----------------------------------------------------------------------------
q3b_sql = """
SELECT
    regional_sales_2025.ProductName AS ProductName,
    regional_sales_2025.Category AS Category,
    COUNT(*) AS AffectedOrders,
    SUM(regional_sales_2025.TotalAmount) AS RevenueLoss
FROM regional_sales_2025
WHERE regional_sales_2025.OrderStatus IN ('Cancelled', 'Returned')
GROUP BY
    regional_sales_2025.ProductName,
    regional_sales_2025.Category
ORDER BY RevenueLoss DESC
LIMIT 3;
"""
run_and_save_query(
    "QUERY 3B: Top 3 Products with Most Revenue Loss",
    q3b_sql,
    "q3b_top3_loss_products.csv",
)

# -----------------------------------------------------------------------------
# QUERY 4: Average Order Value (AOV) by Product Category
# -----------------------------------------------------------------------------
q4_sql = """
SELECT
    regional_sales_2025.Category AS Category,
    COUNT(*) AS CompletedOrderCount,
    ROUND(AVG(regional_sales_2025.TotalAmount), 2) AS AverageOrderValue
FROM regional_sales_2025
WHERE regional_sales_2025.OrderStatus = 'Completed'
GROUP BY regional_sales_2025.Category
ORDER BY AverageOrderValue DESC;
"""
run_and_save_query(
    "QUERY 4: Average Order Value by Product Category",
    q4_sql,
    "q4_category_aov.csv",
)

# -----------------------------------------------------------------------------
# QUERY 5: Top 5 Performing Sales Agents (by Completed Revenue)
# -----------------------------------------------------------------------------
q5_sql = """
SELECT
    regional_sales_2025.SalesAgent AS SalesAgent,
    regional_sales_2025.Region AS Region,
    COUNT(*) AS CompletedOrders,
    SUM(regional_sales_2025.TotalAmount) AS CompletedRevenue
FROM regional_sales_2025
WHERE regional_sales_2025.OrderStatus = 'Completed'
GROUP BY
    regional_sales_2025.SalesAgent,
    regional_sales_2025.Region
ORDER BY CompletedRevenue DESC
LIMIT 5;
"""
run_and_save_query(
    "QUERY 5: Top 5 Performing Sales Agents (by Completed Revenue)",
    q5_sql,
    "q5_top5_agents.csv",
)

# -----------------------------------------------------------------------------
# QUERY 6: Category-Wise Total Sales and Contribution to Grand Total
# -----------------------------------------------------------------------------
q6_sql = """
SELECT
    regional_sales_2025.Category AS Category,
    SUM(regional_sales_2025.TotalAmount) AS CategoryTotalSales,
    SUM(SUM(regional_sales_2025.TotalAmount)) OVER () AS GrandTotalSales,
    ROUND(
        SUM(regional_sales_2025.TotalAmount) * 100.0 / SUM(SUM(regional_sales_2025.TotalAmount)) OVER (),
        2
    ) AS ContributionPercentage
FROM regional_sales_2025
GROUP BY regional_sales_2025.Category
ORDER BY CategoryTotalSales DESC;
"""
run_and_save_query(
    "QUERY 6: Category-Wise Total Sales and Contribution to Grand Total",
    q6_sql,
    "q6_category_contribution.csv",
)

# -----------------------------------------------------------------------------
# QUERY 7: Customers with Highest Frequency of Returns (>= 3 Times)
# -----------------------------------------------------------------------------
q7_sql = """
SELECT
    regional_sales_2025.CustomerID AS CustomerID,
    COUNT(*) AS ReturnCount,
    SUM(regional_sales_2025.TotalAmount) AS ReturnedValue
FROM regional_sales_2025
WHERE regional_sales_2025.OrderStatus = 'Returned'
GROUP BY regional_sales_2025.CustomerID
HAVING COUNT(*) >= 3
ORDER BY ReturnCount DESC, ReturnedValue DESC;
"""
run_and_save_query(
    "QUERY 7: Customers with Highest Frequency of Returns (>= 3 Times)",
    q7_sql,
    "q7_frequent_returners.csv",
)

# Close the database connection cleanly
conn.close()
print("\nAll 7 SQL queries completed successfully! Check the 'outputs/' folder for CSV files.")
