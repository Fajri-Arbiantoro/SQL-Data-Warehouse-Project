-- Data quality check

-- CRM cust_info tables
-- Check for duplicates and NULLS
SELECT 
    cst_id,
    COUNT(*) AS Flag
FROM bronze.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;

-- Check for unwanted spaces
-- Expectation: No results
SELECT 
    cst_firstname
FROM bronze.crm_cust_info
WHERE cst_firstname != TRIM(cst_firstname);         -- Replace column with suspected unwanted spaces

-- Data standrdization & consistency
SELECT DISTINCT 
    cst_gndr,
    cst_marital_status
FROM bronze.crm_cust_info;                          -- NULL, F, M

-- CRM prd_info table
-- Check for duplicates and NULLS
SELECT 
    prd_id,
    COUNT(*) AS Flag
FROM bronze.crm_prd_info
GROUP BY prd_id  
HAVING COUNT(*) > 1 OR prd_id IS NULL;

-- Check for unwanted spaces
-- Expectation: No results
SELECT 
    prd_nm
FROM bronze.crm_prd_info
WHERE prd_nm != TRIM(prd_nm);

-- Check for NULLS or negative number
-- Expectation: No results
SELECT 
    prd_cost
FROM bronze.crm_prd_info
WHERE prd_cost IS NULL OR prd_cost < 0;

-- Data standrdization & consistency
SELECT DISTINCT 
    prd_line
FROM bronze.crm_prd_info;    

-- Check for invalid date orders
SELECT *
FROM bronze.crm_prd_info
WHERE prd_end_dt < prd_start_dt;

-- CRM sales_details table
-- Check unwanted spaces
SELECT 
    sls_ord_num
FROM bronze.crm_sales_details
WHERE sls_ord_num != TRIM(sls_ord_num);

-- Check for invalid dates
SELECT 
    NULLIF(sls_order_dt,0) AS sls_order_dt
FROM bronze.crm_sales_details
WHERE sls_order_dt <= 0 
OR LEN(sls_order_dt) != 8 
OR sls_order_dt > 20500101 
OR sls_order_dt < 19000101;  -- Check for outliers by validating the boundaries of date range

-- Check for invalid dates
SELECT 
    NULLIF(sls_ship_dt,0) AS sls_ship_dt
FROM bronze.crm_sales_details
WHERE sls_ship_dt <= 0 
OR LEN(sls_ship_dt) != 8 
OR sls_ship_dt > 20500101 
OR sls_ship_dt < 19000101;   -- No result

-- Check for invalid dates
SELECT 
    NULLIF(sls_due_dt,0) AS sls_ship_dt
FROM bronze.crm_sales_details
WHERE sls_due_dt <= 0 
OR LEN(sls_due_dt) != 8 
OR sls_due_dt > 20500101 
OR sls_due_dt < 19000101;   -- No result

-- Check for invalid order dates
SELECT 
*
FROM bronze.crm_sales_details
WHERE sls_order_dt > sls_ship_dt OR sls_order_dt > sls_due_dt;      -- No result

-- Check data consistency: between sales, quantity, price
-- >> Sales = Quantity * Price
-- >> Values must not be NULL, zero, or negative

SELECT DISTINCT
    sls_sales AS old_sls_sales,
    sls_quantity,
    sls_price AS old_sls_price,
    CASE 
        WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * ABS(sls_price)
            THEN sls_quantity * ABS(sls_price)
        ELSE sls_sales
    END AS sls_sales,
    CASE 
        WHEN sls_price IS NULL OR sls_price <= 0 
            THEN sls_sales / NULLIF(sls_quantity,0) 
        ELSE sls_price
    END AS sls_price
FROM bronze.crm_sales_details
WHERE sls_sales != sls_quantity * sls_price 
OR sls_sales IS NULL OR sls_quantity IS NULL OR sls_price IS NULL
OR sls_sales <= 0 OR sls_quantity <= 0 OR sls_price <= 0
ORDER BY sls_sales, sls_quantity, sls_price;



-- ERP cust_az12 table
-- Identify out of range dates 
SELECT DISTINCT
    bdate
FROM bronze.erp_cust_az12
WHERE bdate < '1924-01-01' OR bdate > GETDATE()

-- Data standardization & consistency
SELECT DISTINCT
    gen,
    ASCII(RIGHT(gen, 1)) AS last_char_code   -- 13 = carriage return, 10 = line feed
FROM bronze.erp_cust_az12;

-- ERP loc_a101
SELECT * 
FROM bronze.erp_loc_a101

-- Data standardization & consistency
SELECT DISTINCT 
    cntry,
    ASCII(RIGHT(cntry, 1)) AS last_char_code
FROM bronze.erp_loc_a101
ORDER BY cntry;

-- ERP px_cat_g1v2
SELECT *
FROM bronze.erp_px_cat_g1v2

-- Check unwanted spaces
SELECT 
    * 
FROM bronze.erp_px_cat_g1v2
WHERE cat != TRIM(cat) OR subcat != TRIM(subcat) OR maintenance != TRIM(maintenance);

-- Data standardization and consitency
SELECT DISTINCT
    maintenance,
    ASCII(RIGHT(maintenance,1)) AS last_char_code
FROM bronze.erp_px_cat_g1v2