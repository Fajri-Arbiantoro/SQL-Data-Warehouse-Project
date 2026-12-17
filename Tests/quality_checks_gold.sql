/*
===============================================================================
Quality Checks
===============================================================================
Script Purpose:
    This script performs quality checks to validate the integrity, consistency,
    and accuracy of the Gold Layer. These checks ensure:
    - Uniqueness of surrogate keys in dimension tables.
    - Referential integrity between fact and dimension tables.
    - Validation of relationships in the data model for analytical purposes.

Usage Notes:
    - Investigate and resolve any discrepancies found during the checks.
===============================================================================
*/

-- ====================================================================
-- Checking 'gold.dim_customers'
-- ====================================================================
-- Check for Uniqueness of Customer Key in gold.dim_customers
-- Expectation: No results
SELECT 
    customer_key,
    COUNT(*) AS duplicate_count
FROM gold.dim_customers
GROUP BY customer_key
HAVING COUNT(*) > 1;

-- ====================================================================
-- Checking 'gold.dim_products'
-- ====================================================================
-- Check for Uniqueness of Product Key in gold.dim_products
-- Expectation: No results
SELECT 
    product_key,
    COUNT(*) AS duplicate_count
FROM gold.dim_products
GROUP BY product_key
HAVING COUNT(*) > 1;

-- ====================================================================
-- Checking 'gold.fact_sales'
-- ====================================================================
-- Check the data model connectivity between fact and dimensions
-- Expectations: No results
SELECT *
FROM gold.fact_sales AS f  
LEFT JOIN gold.dim_products AS p 
ON p.product_key = f.product_key
LEFT JOIN gold.dim_customers AS c  
ON c.customer_key = f.customer_key
WHERE p.product_key IS NULL OR c.customer_key IS NULL;

-- ====================================================================
-- Check business-key uniqueness in the dimension views
-- Expectation: No results
-- These checks help prevent dimension joins from multiplying fact rows.
-- ====================================================================

-- Customer business key should identify one row in the customer dimension
SELECT
    customer_id,
    COUNT(*) AS duplicate_count
FROM gold.dim_customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Product business key should identify one row in the product dimension
SELECT
    product_number,
    COUNT(*) AS duplicate_count
FROM gold.dim_products
GROUP BY product_number
HAVING COUNT(*) > 1;

-- ====================================================================
-- Check fact view row count against the Silver sales-detail source
-- Expectation: Both counts should be equal.
-- A higher Gold count may indicate duplicate business keys in a dimension
-- causing a one-to-many join where a many-to-one lookup is expected.
-- ====================================================================
SELECT
    (SELECT COUNT(*) FROM silver.crm_sales_details) AS silver_sales_detail_count,
    (SELECT COUNT(*) FROM gold.fact_sales) AS gold_fact_sales_count;
