# Bronze Layer

## Overview

The Bronze Layer is the initial storage layer of the Data Warehouse. Its purpose is to ingest and retain raw data from the source systems with as little alteration as possible.

No data cleansing, standardization, or business transformations are intentionally applied at this stage. Keeping the raw data available provides a reference for comparison, troubleshooting, and subsequent processing.

## Data Sources

The Bronze Layer receives CSV files from two source systems:

- **CRM (Customer Relationship Management):** customer, product, and sales-related data.
- **ERP (Enterprise Resource Planning):** customer, location, and product-category data.

## Table Creation (DDL)

- Created tables under the `bronze` schema.
- Defined the table structures and column data types to accommodate the source CSV data.
- Prepared the destination tables before loading the source files.

## Data Ingestion

The Bronze Layer uses the **Full Load** approach to ingest data.

The loading process follows these steps:

1. Truncate the existing records in each Bronze table.
2. Load the records from the corresponding CRM or ERP CSV file using SQL Server `BULK INSERT`.
3. Repeat the process whenever the loading procedure is executed.

This approach refreshes the Bronze tables with the contents of the source files available at the time of execution.

## Data Transformation

No data cleansing or business transformations are intentionally performed in the Bronze Layer.

The source data is loaded without intentional cleaning or standardization so that it remains available as a raw reference when investigating data quality issues in later layers.

The data is stored in SQL Server tables using the data types defined in the Bronze DDL. Therefore, this is preservation of raw source values at the data-processing level, not a byte-for-byte archive of the original CSV files.

## Stored Procedure

The stored procedure `bronze.load_bronze` automates the ingestion process.

It truncates each Bronze table and then loads the corresponding CSV file. The procedure can be executed again whenever updated source files are available.

## Loading Strategy

**Full Load (TRUNCATE + BULK INSERT)**

The Full Load strategy was selected because it provides a straightforward and repeatable ingestion process for this project.

Each execution replaces the existing table contents with the data currently available in the source CSV files. It does not load only newly added or changed records.
