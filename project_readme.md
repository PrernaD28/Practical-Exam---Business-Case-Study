# Unlocking Revenue: Identifying Bottlenecks in Regional Sales Pipeline

## Overview

This repository contains the complete business case analysis for **"Unlocking Revenue: Identifying Bottlenecks in Regional Sales Pipeline"**, a standalone Business Analyst practical exam. The goal is to analyze a retail chain's 2025 sales transaction dataset using **SQL** and visualize key metrics in an interactive **Excel Dashboard** (`BottleneckDashboard.xlsx`) to pinpoint underperforming regions, revenue leakage, and high-value opportunities.

---

## Project Structure & Deliverables

| File | Description |
| :--- | :--- |
| `RegionalSales2025.csv` | Synthetic dataset containing 5,000 retail transactions across all 12 months of 2025. |
| `SalesBottleneck.sql` | Complete MySQL script with database setup, table creation, and all 7 analytical queries saved to temporary tables. |
| `SalesBottleneck_VSCode.py` | Optional Python/SQLite runner to execute all 7 SQL queries locally in VS Code and export results to CSV (`outputs/`). |
| `BottleneckDashboard.xlsx` | Interactive Excel Business Dashboard featuring KPI cards, dynamic filter dropdowns, a Region vs. Category heatmap, and charts. |
| `ExecutiveSummary.txt` | Concise business report outlining key bottlenecks, root causes, and recommended actions. |
| `README.md` | Project documentation and step-by-step usage guide (this file). |

---

## Dataset Schema (`RegionalSales2025.csv`)

- **Volume:** 5,000 rows (`2025-01-01` to `2025-12-31`)
- **Regions:** `East`, `West`, `North`, `South`
- **Categories:** `Electronics`, `Apparel`, `Home & Kitchen`, `Beauty & Personal Care`, `Sports & Fitness`
- **Order Statuses:** `Completed`, `Cancelled`, `Returned`

| Column | Description |
| :--- | :--- |
| `OrderID` | Unique order identifier |
| `Date` | Date of transaction |
| `CustomerID` | Unique customer identifier |
| `Region` | Region of sale (`East`, `West`, `North`, `South`) |
| `ProductName` | Name of product |
| `Category` | Product category |
| `Quantity` | Number of units sold |
| `UnitPrice` | Unit selling price |
| `TotalAmount` | Total sales amount ($\text{Quantity} \times \text{UnitPrice}$) |
| `OrderStatus` | Order status (`Completed`, `Cancelled`, `Returned`) |
| `SalesAgent` | Assigned sales agent for the region |

---

## Part 1 — SQL Analysis (`SalesBottleneck.sql`)

The SQL script creates and populates temporary tables for each of the 7 required business questions:

1. **Monthly Trend of Sales Across All Regions:** Tracks monthly order counts, gross sales, and completed sales across all four regions.
2. **Cancellation & Return Percentages per Region:** Calculates the exact rate of `Cancelled` and `Returned` orders relative to total order volume per region.
3. **Top 3 Regions & Products with Most Revenue Loss:** Ranks both the top 3 regions (`3A`) and top 3 products (`3B`) losing the most revenue from cancelled and returned orders.
4. **Average Order Value (AOV) by Product Category:** Computes completed order counts and average realized order value for each category.
5. **Top 5 Performing Sales Agents:** Lists the top 5 agents ranked by total `Completed` revenue.
6. **Category-Wise Total Sales & Contribution:** Shows each category's total sales alongside its percentage share of the grand total using a SQL window function.
7. **Customers with Highest Frequency of Returns ($\ge 3$ Times):** Flags repeat returners with 3 or more `Returned` orders and their total returned value.

---

## Part 2 — Interactive Dashboard (`BottleneckDashboard.xlsx`)

The Excel workbook is organized into four tabs:

- **`Dashboard`:**
  - **Dynamic Filters:** Dropdown filters for `Region`, `Category`, and `SalesAgent` (`All` plus individual values) that recalculate all KPIs, tables, and charts via `SUMIFS`/`COUNTIFS` formulas.
  - **4 KPI Cards:** Total Completed Sales, Total Cancellations, Average Order Value, and Most Returned Product.
  - **Region vs. Category Sales Heatmap:** Conditional-formatted matrix showing revenue concentration alongside `Cancelled %`, `Returned %`, and `Revenue Loss`.
  - **Stacked Bar Chart:** `OrderStatus` (`Completed`, `Cancelled`, `Returned`) broken down by `Region`.
  - **Line Chart:** Monthly sales trend across 2025 (`GrossSales` vs. `CompletedSales`).
- **`SQL_Summary`:** Formatted tables presenting the outputs of SQL queries Q2–Q7.
- **`Calculations`:** Dynamic formula engine linking the `Dashboard` filters to `RawData`.
- **`RawData`:** Complete 5,000-row dataset with a `SalesMonth` helper column and AutoFilters.

---

## How to Run

### Option A: MySQL (Recommended for Submission)
1. Open **MySQL Workbench** or the **MySQL Command Line Client**.
2. Create the database and table by running the setup section of `SalesBottleneck.sql`.
3. Import `RegionalSales2025.csv` into `sales_bottleneck_db.regional_sales_2025` using the **Table Data Import Wizard** (or `LOAD DATA INFILE`).
4. Run `SalesBottleneck.sql` to generate all temporary tables and view query outputs.
5. Optionally export query results to CSV from the result grid or uncomment the `INTO OUTFILE` block at the bottom of the script.

### Option B: VS Code (Python + SQLite)
1. Place `RegionalSales2025.csv` and `SalesBottleneck_VSCode.py` in the same folder.
2. Open a terminal in VS Code and run:
   ```bash
   python SalesBottleneck_VSCode.py
   ```
3. All query results will print cleanly in the terminal and be exported as `.csv` files inside the `outputs/` folder.

### Opening the Dashboard
1. Open `BottleneckDashboard.xlsx` in Microsoft Excel.
2. Go to the **`Dashboard`** tab and use the **Region**, **Category**, and **SalesAgent** dropdowns to filter the view interactively.

---

## Key Insights & Bottlenecks

- **Underperforming Region:** The **South** region exhibits the highest cancellation (`22.0%`) and return (`20.8%`) rates, making it the primary driver of regional revenue leakage.
- **High-Loss Products:** `Air Purifier` (51 returns), `Smart Watch` (44 returns), and `Wireless Earbuds` (42 returns) lead product-level return volume and should be prioritized for quality/listing reviews.
- **Repeat Returners:** 65 customers have **3 or more returned orders**, highlighting a concentrated segment for post-purchase support or return-policy review.
- **Actionable Next Steps:** Audit fulfillment and agent workflows in the **South** region, review product expectations/quality for top returned electronics and home items, and double down on high-performing categories and sales agents.

---

## Final Submission Checklist

- [x] `SalesBottleneck.sql` — SQL script with all 7 analysis queries
- [x] `BottleneckDashboard.xlsx` — Completed interactive dashboard
- [x] `ExecutiveSummary.txt` — Key insights & suggested actions (ready to include alongside this README)