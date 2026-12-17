-- =============================================================================
-- Project Title: Unlocking Revenue: Identifying Bottlenecks in Regional Sales Pipeline
-- File Name    : SalesBottleneck.sql
-- Environment  : MySQL 8.0+ / MySQL Command Line / MySQL Workbench / VS Code
-- Dataset      : RegionalSales2025.csv (5,000 transactions, Jan-Dec 2025)
-- Description  : Complete SQL analysis script answering all 7 practical exam
--                questions with temporary tables and full, readable table names.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- STEP 0: DATABASE & TABLE SETUP
-- -----------------------------------------------------------------------------
-- Create the database if it does not already exist, then switch to it.
CREATE DATABASE IF NOT EXISTS sales_bottleneck_db;
USE sales_bottleneck_db;

-- Create the main sales table matching RegionalSales2025.csv columns.
CREATE TABLE IF NOT EXISTS regional_sales_2025 (
    OrderID VARCHAR(20),
    Date DATE,
    CustomerID VARCHAR(20),
    Region VARCHAR(20),
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Quantity INT,
    UnitPrice DECIMAL(10, 2),
    TotalAmount DECIMAL(12, 2),
    OrderStatus VARCHAR(20),
    SalesAgent VARCHAR(100)
);

-- NOTE: Import RegionalSales2025.csv into `regional_sales_2025` before running
-- the analysis queries below (via MySQL Workbench Table Data Import Wizard
-- or LOAD DATA INFILE).

-- Quick verification check (expected: 5000 rows)
SELECT COUNT(*) AS TotalRows FROM regional_sales_2025;
SELECT * FROM regional_sales_2025 LIMIT 5;


-- =============================================================================
-- QUERY 1: Monthly Trend of Sales Across All Regions
-- Purpose: Track how Gross Sales and Completed Sales trend month by month
--          across East, West, North, and South regions throughout 2025.
-- =============================================================================
DROP TEMPORARY TABLE IF EXISTS tmp_q1_monthly_region_sales;

CREATE TEMPORARY TABLE tmp_q1_monthly_region_sales AS
SELECT
    DATE_FORMAT(regional_sales_2025.Date, '%Y-%m') AS SalesMonth,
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
    DATE_FORMAT(regional_sales_2025.Date, '%Y-%m'),
    regional_sales_2025.Region
ORDER BY
    SalesMonth ASC,
    regional_sales_2025.Region ASC;

-- Display Query 1 output
SELECT * FROM tmp_q1_monthly_region_sales;


-- =============================================================================
-- QUERY 2: Percentage of Canceled and Returned Orders Per Region
-- Purpose: Identify which regions suffer the highest cancellation and return
--          rates relative to their total order volume.
-- =============================================================================
DROP TEMPORARY TABLE IF EXISTS tmp_q2_region_cancel_return_pct;

CREATE TEMPORARY TABLE tmp_q2_region_cancel_return_pct AS
SELECT
    regional_sales_2025.Region AS Region,
    COUNT(*) AS TotalOrders,
    SUM(
        CASE
            WHEN regional_sales_2025.OrderStatus = 'Cancelled' THEN 1
            ELSE 0
        END
    ) AS CancelledOrders,
    ROUND(
        (
            SUM(
                CASE
                    WHEN regional_sales_2025.OrderStatus = 'Cancelled' THEN 1
                    ELSE 0
                END
            ) * 100.0
        ) / COUNT(*),
        2
    ) AS CancelledPercentage,
    SUM(
        CASE
            WHEN regional_sales_2025.OrderStatus = 'Returned' THEN 1
            ELSE 0
        END
    ) AS ReturnedOrders,
    ROUND(
        (
            SUM(
                CASE
                    WHEN regional_sales_2025.OrderStatus = 'Returned' THEN 1
                    ELSE 0
                END
            ) * 100.0
        ) / COUNT(*),
        2
    ) AS ReturnedPercentage
FROM regional_sales_2025
GROUP BY regional_sales_2025.Region
ORDER BY CancelledPercentage DESC, ReturnedPercentage DESC;

-- Display Query 2 output
SELECT * FROM tmp_q2_region_cancel_return_pct;


-- =============================================================================
-- QUERY 3A: Top 3 Regions with Most Revenue Loss (Cancelled / Returned)
-- Purpose: Pinpoint the 3 regions losing the most potential revenue.
-- =============================================================================
DROP TEMPORARY TABLE IF EXISTS tmp_q3_top3_loss_regions;

CREATE TEMPORARY TABLE tmp_q3_top3_loss_regions AS
SELECT
    regional_sales_2025.Region AS Region,
    COUNT(*) AS AffectedOrders,
    SUM(regional_sales_2025.TotalAmount) AS RevenueLoss
FROM regional_sales_2025
WHERE regional_sales_2025.OrderStatus IN ('Cancelled', 'Returned')
GROUP BY regional_sales_2025.Region
ORDER BY RevenueLoss DESC
LIMIT 3;

-- Display Query 3A output
SELECT * FROM tmp_q3_top3_loss_regions;


-- =============================================================================
-- QUERY 3B: Top 3 Products with Most Revenue Loss (Cancelled / Returned)
-- Purpose: Pinpoint the 3 products losing the most revenue from cancellations
--          and returns so product quality/logistics can be reviewed.
-- =============================================================================
DROP TEMPORARY TABLE IF EXISTS tmp_q3_top3_loss_products;

CREATE TEMPORARY TABLE tmp_q3_top3_loss_products AS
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

-- Display Query 3B output
SELECT * FROM tmp_q3_top3_loss_products;


-- =============================================================================
-- QUERY 4: Average Order Value (AOV) by Product Category
-- Purpose: Measure average realized order value for Completed orders in each
--          product category.
-- =============================================================================
DROP TEMPORARY TABLE IF EXISTS tmp_q4_category_aov;

CREATE TEMPORARY TABLE tmp_q4_category_aov AS
SELECT
    regional_sales_2025.Category AS Category,
    COUNT(*) AS CompletedOrderCount,
    ROUND(AVG(regional_sales_2025.TotalAmount), 2) AS AverageOrderValue
FROM regional_sales_2025
WHERE regional_sales_2025.OrderStatus = 'Completed'
GROUP BY regional_sales_2025.Category
ORDER BY AverageOrderValue DESC;

-- Display Query 4 output
SELECT * FROM tmp_q4_category_aov;


-- =============================================================================
-- QUERY 5: Top 5 Performing Sales Agents (by Completed Revenue)
-- Purpose: Highlight the top 5 revenue-generating agents based on Completed
--          orders only.
-- =============================================================================
DROP TEMPORARY TABLE IF EXISTS tmp_q5_top5_agents;

CREATE TEMPORARY TABLE tmp_q5_top5_agents AS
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

-- Display Query 5 output
SELECT * FROM tmp_q5_top5_agents;


-- =============================================================================
-- QUERY 6: Category-Wise Total Sales and Contribution to Grand Total
-- Purpose: Show each category's total sales alongside its percentage share of
--          overall company revenue using a SQL window function.
-- =============================================================================
DROP TEMPORARY TABLE IF EXISTS tmp_q6_category_contribution;

CREATE TEMPORARY TABLE tmp_q6_category_contribution AS
SELECT
    regional_sales_2025.Category AS Category,
    SUM(regional_sales_2025.TotalAmount) AS CategoryTotalSales,
    SUM(SUM(regional_sales_2025.TotalAmount)) OVER () AS GrandTotalSales,
    ROUND(
        (
            SUM(regional_sales_2025.TotalAmount) * 100.0
        ) / SUM(SUM(regional_sales_2025.TotalAmount)) OVER (),
        2
    ) AS ContributionPercentage
FROM regional_sales_2025
GROUP BY regional_sales_2025.Category
ORDER BY CategoryTotalSales DESC;

-- Display Query 6 output
SELECT * FROM tmp_q6_category_contribution;


-- =============================================================================
-- QUERY 7: Customers with Highest Frequency of Returns (>= 3 Times)
-- Purpose: Flag repeat returners with 3 or more Returned orders to investigate
--          dissatisfaction, product mismatch, or return abuse.
-- =============================================================================
DROP TEMPORARY TABLE IF EXISTS tmp_q7_frequent_returners;

CREATE TEMPORARY TABLE tmp_q7_frequent_returners AS
SELECT
    regional_sales_2025.CustomerID AS CustomerID,
    COUNT(*) AS ReturnCount,
    SUM(regional_sales_2025.TotalAmount) AS ReturnedValue
FROM regional_sales_2025
WHERE regional_sales_2025.OrderStatus = 'Returned'
GROUP BY regional_sales_2025.CustomerID
HAVING COUNT(*) >= 3
ORDER BY ReturnCount DESC, ReturnedValue DESC;

-- Display Query 7 output
SELECT * FROM tmp_q7_frequent_returners;


-- =============================================================================
-- OPTIONAL: CSV EXPORT TEMPLATE (Uncomment and adjust path if needed)
-- Run SHOW VARIABLES LIKE 'secure_file_priv'; to check your allowed folder.
-- =============================================================================
/*
SELECT * FROM tmp_q1_monthly_region_sales
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 26.7/Uploads/q1_monthly_region_sales.csv'
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n';

SELECT * FROM tmp_q2_region_cancel_return_pct
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 26.7/Uploads/q2_region_cancel_return_pct.csv'
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n';

SELECT * FROM tmp_q3_top3_loss_regions
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 26.7/Uploads/q3a_top3_loss_regions.csv'
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n';

SELECT * FROM tmp_q3_top3_loss_products
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 26.7/Uploads/q3b_top3_loss_products.csv'
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n';

SELECT * FROM tmp_q4_category_aov
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 26.7/Uploads/q4_category_aov.csv'
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n';

SELECT * FROM tmp_q5_top5_agents
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 26.7/Uploads/q5_top5_agents.csv'
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n';

SELECT * FROM tmp_q6_category_contribution
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 26.7/Uploads/q6_category_contribution.csv'
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n';

SELECT * FROM tmp_q7_frequent_returners
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 26.7/Uploads/q7_frequent_returners.csv'
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n';
*/
