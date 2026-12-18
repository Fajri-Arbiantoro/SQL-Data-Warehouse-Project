# Silver Layer

## Overview

The Silver Layer is responsible for cleaning, transforming, and standardizing the raw data received from the Bronze Layer.

Data cleansing and transformation operations are applied to improve data quality, consistency, and reliability before the data is processed further.

## Data Source

The Silver Layer receives data from the Bronze Layer, which contains raw data extracted from the CRM and ERP source systems.

## Table Creation (DDL)

- Created tables under the `silver` schema.
- Redefined column data types where necessary to support the cleaned and transformed data, rather than simply copying every Bronze column definition.
- Converted date-related columns from `INT` in Bronze to `DATE` in Silver where appropriate. For example, the sales order, shipping, and due-date fields are stored as `DATE` in Silver.
- Added a metadata column, `dwh_create_date`, to each Silver table with a `DATETIME2` data type and a `GETDATE()` default value.

The Silver table structures are designed to accommodate the cleaned and transformed data.

## Transformation Rules by Table

| Table | Rules |
|---|---|
| `crm_cust_info` | Trim names, map marital status and gender codes, keep the latest record per customer |
| `crm_prd_info` | Split product key into `cat_id` and `prd_key`, set NULL cost to 0, map product line codes, derive end date from the next start date |
| `crm_sales_details` | Set invalid dates to NULL, recalculate inconsistent sales, derive invalid prices |
| `erp_cust_az12` | Remove `NAS` prefix, set future birthdates to NULL, standardize gender |
| `erp_loc_a101` | Remove hyphens from `cid`, standardize country names, label blanks as `Unknown` |
| `erp_px_cat_g1v2` | Remove hidden whitespace from `maintenance` |

## Data Cleansing and Transformation

Several data-cleaning and transformation techniques are implemented, including:

- Handling NULL or invalid values.
- Removing unwanted spaces and hidden whitespace characters.
- Standardizing categorical values such as gender, marital status, country, and product line.
- Converting values into appropriate data types and formats.
- Deriving or restructuring values where needed, such as separating the category identifier and product key from the CRM product key.
- Applying business rules to improve data consistency.

### Customer Data Deduplication and Validation

For the CRM customer table (`crm_cust_info`), additional data-quality rules are applied:

- Excluded records with NULL customer IDs because the customer ID is an important identifier used to connect customer information across CRM and ERP source data.
- Removed duplicate customer records using `ROW_NUMBER()`, partitioning records by customer ID and ordering them by customer creation date in descending order.
- Retained only the most recent record for each customer ID.

These operations help maintain consistent customer records and support more reliable data integration. Excluding NULL customer IDs does not, by itself, guarantee that every remaining CRM customer has a matching ERP record; that relationship requires a separate validation.

## Data Quality Challenge: Hidden Characters

During the data-cleaning process, the distinct values returned from the Bronze data did not match the instructor's results when inspecting gender and country values.

Further investigation revealed that some source values contained hidden whitespace characters, including spaces, tabs, carriage returns, and line breaks. These characters can make values that look identical appear as different values during distinct-value checks or prevent expected standardization rules from matching.

To address this, additional cleaning logic was applied before standardizing the affected ERP gender and country values. The SQL uses `TRIM` with explicitly specified whitespace characters, including a space, tab, line feed, and carriage return.

This experience highlighted the importance of inspecting raw source data rather than assuming that values are already clean or consistently formatted.

## Data Loading

After the cleansing and transformation operations are applied, the processed records are inserted into their corresponding Silver tables.

The original source data remains available in the Bronze Layer for comparison and troubleshooting.

## Stored Procedure

The stored procedure `silver.load_silver` automates the transformation and loading process from Bronze to Silver.

The procedure can be executed repeatedly to refresh the Silver tables using the latest available data in Bronze.

## Loading Metadata

Each Silver table includes a `dwh_create_date` metadata column with a default value of `GETDATE()`.

This timestamp records when a row is inserted into the Silver table. It can help with troubleshooting and data investigation by showing when the current row version was loaded. It represents the Silver-layer load/insertion time, not necessarily when the record was originally created or modified in the source system.

## Loading Strategy

**Full Load (TRUNCATE + INSERT)**

The Silver Layer uses a Full Load approach:

1. Existing records are removed from the target Silver table using `TRUNCATE TABLE`.
2. Cleansed and transformed records are inserted from the corresponding Bronze table.

This refreshes the Silver tables using the latest available Bronze data whenever the stored procedure is executed.

### Validation Results

| Check | Result |
|---|---|
| Duplicate or NULL primary keys | None |
| Unwanted spaces in text fields | None |
| Negative or NULL product cost | None |
| Order date after ship or due date | None |
| Sales ≠ quantity × price | None |
| Invalid order dates in Bronze | 19, converted to NULL in Silver |
| Birthdates before 1924 | 15 distinct dates (update after your decision) |
