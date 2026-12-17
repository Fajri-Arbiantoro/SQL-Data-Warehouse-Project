/*
===============================================================================
Silver Layer Data Quality Tests
===============================================================================
Purpose:
    Validate the completeness, uniqueness, standardization, and consistency
    of the Silver Layer after executing silver.load_silver.

How to use:
    1. Execute silver.load_silver.
    2. Run this script.
    3. Review each result set. Any returned rows indicate records to investigate.

Notes:
    - These are diagnostic queries; they do not modify table data.
    - Bronze and Silver row counts are not expected to match for
      silver.crm_cust_info because the load procedure keeps the latest record
      for each cst_id.
===============================================================================
*/

USE DataWarehouse;
GO

/*=============================================================================
  1. ROW COUNT CHECKS
  Compare Bronze and Silver counts. Customer count can decrease because the
  Silver load deduplicates cst_id; other tables are expected to retain rows.
=============================================================================*/

SELECT 'crm_cust_info' AS table_name,
       (SELECT COUNT(*) FROM bronze.crm_cust_info) AS bronze_row_count,
       (SELECT COUNT(*) FROM silver.crm_cust_info) AS silver_row_count
UNION ALL
SELECT 'crm_prd_info',
       (SELECT COUNT(*) FROM bronze.crm_prd_info),
       (SELECT COUNT(*) FROM silver.crm_prd_info)
UNION ALL
SELECT 'crm_sales_details',
       (SELECT COUNT(*) FROM bronze.crm_sales_details),
       (SELECT COUNT(*) FROM silver.crm_sales_details)
UNION ALL
SELECT 'erp_cust_az12',
       (SELECT COUNT(*) FROM bronze.erp_cust_az12),
       (SELECT COUNT(*) FROM silver.erp_cust_az12)
UNION ALL
SELECT 'erp_loc_a101',
       (SELECT COUNT(*) FROM bronze.erp_loc_a101),
       (SELECT COUNT(*) FROM silver.erp_loc_a101)
UNION ALL
SELECT 'erp_px_cat_g1v2',
       (SELECT COUNT(*) FROM bronze.erp_px_cat_g1v2),
       (SELECT COUNT(*) FROM silver.erp_px_cat_g1v2);


/*=============================================================================
  2. PRIMARY KEY / DUPLICATE CHECKS
  Expected result: no rows.
=============================================================================*/

-- Customer ID should be unique after ROW_NUMBER() deduplication.
SELECT cst_id, COUNT(*) AS duplicate_count
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1;

-- Product ID should be unique.
SELECT prd_id, COUNT(*) AS duplicate_count
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1;


/*=============================================================================
  3. NULL CHECKS FOR IMPORTANT KEYS
  Expected result: no rows for these key columns.
=============================================================================*/

SELECT *
FROM silver.crm_cust_info
WHERE cst_id IS NULL;

SELECT *
FROM silver.crm_prd_info
WHERE prd_id IS NULL
   OR prd_key IS NULL;

SELECT *
FROM silver.crm_sales_details
WHERE sls_ord_num IS NULL
   OR sls_prd_key IS NULL
   OR sls_cust_id IS NULL;

SELECT *
FROM silver.erp_cust_az12
WHERE cid IS NULL;

SELECT *
FROM silver.erp_loc_a101
WHERE cid IS NULL;

SELECT *
FROM silver.erp_px_cat_g1v2
WHERE id IS NULL;


/*=============================================================================
  4. STANDARDIZATION CHECKS
  Expected result: no rows outside the approved values.
=============================================================================*/

SELECT *
FROM silver.crm_cust_info
WHERE cst_marital_status NOT IN ('Single', 'Married', 'Unknown')
   OR cst_marital_status IS NULL
   OR cst_gndr NOT IN ('Female', 'Male', 'Unknown')
   OR cst_gndr IS NULL;

SELECT *
FROM silver.crm_prd_info
WHERE prd_line NOT IN ('Mountain', 'Road', 'Other Sales', 'Touring', 'Unknown')
   OR prd_line IS NULL;

SELECT *
FROM silver.erp_cust_az12
WHERE gen NOT IN ('Female', 'Male', 'Unknown')
   OR gen IS NULL;


/*=============================================================================
  5. DATE VALIDATION
  Check invalid date ranges and future birth dates.
=============================================================================*/

-- Product end date should not be earlier than its start date.
SELECT *
FROM silver.crm_prd_info
WHERE prd_end_dt IS NOT NULL
  AND prd_end_dt < prd_start_dt;

-- Birth dates in the future should have been converted to NULL.
SELECT *
FROM silver.erp_cust_az12
WHERE bdate > CAST(GETDATE() AS DATE);

-- Order, ship, and due dates should follow the expected sequence when present.
SELECT *
FROM silver.crm_sales_details
WHERE (sls_order_dt IS NOT NULL AND sls_ship_dt IS NOT NULL
       AND sls_ship_dt < sls_order_dt)
   OR (sls_ship_dt IS NOT NULL AND sls_due_dt IS NOT NULL
       AND sls_due_dt < sls_ship_dt);


/*=============================================================================
  6. SALES MEASURE VALIDATION
  Review invalid quantities/prices and sales values that do not reconcile
  with quantity multiplied by price.
=============================================================================*/

SELECT *
FROM silver.crm_sales_details
WHERE sls_quantity IS NULL
   OR sls_quantity <= 0
   OR sls_price IS NULL
   OR sls_price <= 0
   OR sls_sales IS NULL
   OR sls_sales <= 0;

SELECT *
FROM silver.crm_sales_details
WHERE sls_sales <> sls_quantity * sls_price;


/*=============================================================================
  7. REFERENTIAL INTEGRITY CHECKS
  Expected result: no rows. These checks identify sales records whose
  customer or product key cannot be found in the corresponding Silver table.
=============================================================================*/

-- Sales records with no matching customer.
SELECT s.*
FROM silver.crm_sales_details AS s
LEFT JOIN silver.crm_cust_info AS c
    ON s.sls_cust_id = c.cst_id
WHERE c.cst_id IS NULL;

-- Sales records with no matching product.
SELECT s.*
FROM silver.crm_sales_details AS s
LEFT JOIN silver.crm_prd_info AS p
    ON s.sls_prd_key = p.prd_key
WHERE p.prd_key IS NULL;


/*=============================================================================
  8. TRIM / WHITESPACE CHECKS
  Expected result: no rows for the selected descriptive columns.
=============================================================================*/

SELECT *
FROM silver.crm_cust_info
WHERE cst_firstname <> TRIM(cst_firstname)
   OR cst_lastname <> TRIM(cst_lastname);

SELECT *
FROM silver.crm_prd_info
WHERE prd_nm <> TRIM(prd_nm);

SELECT *
FROM silver.erp_px_cat_g1v2
WHERE cat <> TRIM(cat)
   OR subcat <> TRIM(subcat)
   OR maintenance <> TRIM(maintenance);
GO
