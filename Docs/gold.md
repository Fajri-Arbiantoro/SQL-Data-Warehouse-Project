# Gold Layer

## Overview

The Gold Layer is the presentation layer of the data warehouse. It organizes the cleansed and transformed Silver data into business-oriented datasets that can be queried for analytics and reporting.

This project implements the Gold Layer using **SQL views** rather than physically stored dimension and fact tables. The views combine data from the Silver Layer and expose a star-schema structure consisting of two dimensions and one fact view.

## Data Model

The Gold Layer contains three views:

| View | Type | Purpose |
|---|---|---|
| `gold.dim_customers` | Dimension view | Combines CRM customer information with ERP demographic and geographic attributes. |
| `gold.dim_products` | Dimension view | Combines CRM product information with ERP product-category attributes and keeps current product records. |
| `gold.fact_sales` | Fact view | Exposes sales transaction details and looks up the corresponding customer and product surrogate keys. |

### Star Schema

The fact view is connected to the customer and product dimension views:

- `gold.fact_sales.customer_key` references `gold.dim_customers.customer_key`.
- `gold.fact_sales.product_key` references `gold.dim_products.product_key`.

The fact view uses LEFT JOINs so that sales-detail records remain visible even when a matching dimension record is not found. In such cases, the corresponding dimension key is NULL and should be investigated through the Gold quality checks.

## Dimension Views

### 1. `gold.dim_customers`

**Purpose:** Provides a consolidated customer view by combining CRM customer information with ERP customer demographic and location data.

**Source tables:**
- `silver.crm_cust_info` — primary customer attributes.
- `silver.erp_cust_az12` — birthdate and ERP gender.
- `silver.erp_loc_a101` — country information.

**Transformations and business rules:**
- Uses the CRM customer table as the base dataset.
- Enriches customer records with ERP data through LEFT JOINs using the customer business key (`cst_key` / `cid`).
- Uses CRM as the preferred source for gender.
- When CRM gender is `Unknown`, uses ERP gender; if ERP gender is also unavailable, the result is `Unknown`.
- Renames source columns into more descriptive analytical column names.
- Generates `customer_key` using `ROW_NUMBER() OVER (ORDER BY cst_id)`.

**Surrogate key behaviour:** The customer key is calculated when the view is queried. It is not stored permanently. Because the row number is based on the current result set, adding or removing customers can change the generated keys. The key is therefore suitable for this project's view-based Full Load design, but it is not a persistent key for downstream systems that store it independently.

### 2. `gold.dim_products`

**Purpose:** Provides product information enriched with product category and subcategory attributes.

**Source tables:**
- `silver.crm_prd_info` — product details.
- `silver.erp_px_cat_g1v2` — product category, subcategory, and maintenance information.

**Transformations and business rules:**
- Uses the CRM product table as the base dataset.
- Enriches product records with ERP category attributes through a LEFT JOIN using the category identifier.
- Filters the product records using `prd_end_dt IS NULL` to retain current product records and exclude historical product versions.
- Renames source columns into more descriptive analytical column names.
- Generates `product_key` using `ROW_NUMBER() OVER (ORDER BY prd_start_dt, prd_key)`.

**Surrogate key behaviour:** The product key is dynamically calculated when the view is queried. It is not a permanently stored identifier and may change when the current product result set changes.

## Fact View

### 3. `gold.fact_sales`

**Purpose:** Provides sales transaction details for analytical use and connects each sales record to the customer and product dimensions.

**Source table:**
- `silver.crm_sales_details` — cleansed sales transaction details.

**Joins:**
- Joins to `gold.dim_products` using the product business identifier (`sls_prd_key = product_number`).
- Joins to `gold.dim_customers` using the customer business identifier (`sls_cust_id = customer_id`).

**Output columns:**
- `order_number`
- `product_key`
- `customer_key`
- `order_date`
- `shipping_date`
- `due_date`
- `sales_amount`
- `quantity`
- `price`

**Grain:** Each row represents a sales-detail record from `silver.crm_sales_details`. The order number identifies the sales order and should not automatically be treated as unique at the sales-detail row level.

The fact view retrieves the generated dimension keys through the joins. Since both dimension views calculate their keys from the current Silver data, the fact view obtains keys that correspond to the current dimension-view result.

## Loading and Refresh Strategy

The Bronze and Silver Layers use Full Load processing:
- Bronze tables are truncated and reloaded from the source CSV files.
- Silver tables are truncated and repopulated from Bronze after cleansing and transformation.

The Gold Layer consists of views, so it does not have a separate data-loading procedure. The views return results based on the current contents of the Silver tables whenever they are queried.

## Surrogate Key Design Consideration

This project generates dimension surrogate keys with `ROW_NUMBER()` because the Gold Layer is implemented as views and the project uses a Full Load workflow.

This approach is straightforward for a learning project and ensures that the fact view can look up the keys generated by the dimension views at query time. However, the generated keys are not guaranteed to remain stable between changes to the underlying data.

A production-oriented warehouse that needs persistent surrogate keys would commonly store dimensions in physical tables and manage key assignment during the ETL process. An `IDENTITY` column can generate keys for inserted rows, but preserving keys across reloads also requires a loading strategy that does not truncate and recreate the entire dimension table.

## Data Quality Validation

The repository includes `Tests/quality_checks_gold.sql`, which checks:
- Uniqueness of generated customer and product surrogate keys.
- Uniqueness of customer and product business keys in the dimension views, helping prevent joins from multiplying fact rows.
- Whether each fact record can be matched to both dimension views through its surrogate keys.
- Whether the Gold fact-view row count matches the Silver sales-detail row count. A higher Gold count can indicate duplicate business keys in a dimension causing a join to multiply sales-detail records.

The referential-integrity check is especially important because the fact view uses LEFT JOINs. Unmatched business identifiers result in NULL dimension keys rather than causing the sales record to be removed.

Run the Gold quality checks after the Bronze and Silver loading procedures have completed and the Gold views have been created.

### Validation Results

| Check | Result |
|---|---|
| Duplicate customer and product surrogate keys | None |
| Duplicate `customer_id` | None |
| Sales rows without a matching dimension | None |
| Silver vs Gold sales row count | 60,398 = 60,398 |

## Related Scripts and Documentation

- [Gold view definitions](../Scripts/gold/ddl_gold.sql)
- [Gold data quality checks](../Tests/quality_checks_gold.sql)
- [Gold data catalog](data_catalog.md)
- [Bronze Layer documentation](bronze.md)
- [Silver Layer documentation](silver.md)
