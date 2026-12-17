# Data Warehouse and Analytics Project

## Project Overview

This project focuses on building a modern data warehouse using SQL Server and the Medallion Architecture approach, consisting of three layers: Bronze, Silver, and Gold.

The objective is to integrate data from different business systems, transform raw data into clean and structured datasets, and prepare business-ready data for Data Analysts to perform analysis and Business Stakeholders to support informed decision-making.

This project is developed as part of my learning journey, following the Udemy course by **Baraa Khatib Salkini**, also known as **Data With Baraa**.

## Data Sources

The project uses data from two source systems:

- **ERP (Enterprise Resource Planning):** Provides business and transactional data.
- **CRM (Customer Relationship Management):** Provides customer-related data.

The source data is provided through CSV files and is ingested into the data warehouse for further processing and transformation.

## Data Architecture

The project follows the Medallion Architecture approach, implemented using three separate schemas within a single SQL Server database:

- **Bronze Layer:** Stores source data ingested from ERP and CRM CSV files.
- **Silver Layer:** Handles data cleaning, standardization, validation, and transformation.
- **Gold Layer:** Exposes business-ready dimension and fact views designed for analytical queries and reporting.

### Architecture Diagram

The diagram below illustrates the overall architecture of the data warehouse and its three-layer structure.

![Data Warehouse Architecture](Images/data_architecture.drawio.png)

## Data Flow

The data flow diagram provides a visual overview of how data moves through the data warehouse process, from the source systems toward the analytical layers.

![Data Flow](Images/data_flow_diagram.drawio.png)

## Data Integration

The data integration diagram illustrates how data from the CRM and ERP source systems is connected and combined in the warehouse.

![Data Integration](Images/data_integration.png)

## Data Model

The Gold Layer follows a star-schema design, with the sales fact view connected to customer and product dimension views.

![Data Model](Images/data_model.png)

## Data Ingestion and Loading

Data from ERP and CRM source systems is provided through CSV files. The project uses SQL Server's `BULK INSERT` command to import the source data into the Bronze Layer.

Bronze tables are created manually using SQL Server `CREATE TABLE` statements. Conditional checks using `OBJECT_ID()` and `DROP TABLE` are included in the DDL script to support re-creating the table structures during development.

The Bronze and Silver layers use a Full Load approach: existing records are truncated and reloaded when their respective stored procedures are executed. The Gold Layer is implemented with SQL views, which return results based on the current Silver data when queried.

The SQL Server instance runs in a Docker container, and the CSV files are made accessible to SQL Server through the container's file system.

## Repository Guide

| Folder / File | Description |
|---|---|
| `Scripts/init_database.sql` | Creates the `DataWarehouse` database and the Bronze, Silver, and Gold schemas. **Warning:** running this script drops and recreates the database if it already exists. |
| `Scripts/bronze/` | Bronze table definitions and the source-to-Bronze loading procedure. |
| `Scripts/silver/` | Silver table definitions and the Bronze-to-Silver transformation/loading procedure. |
| `Scripts/gold/` | Gold dimension and fact view definitions. |
| `Tests/` | SQL scripts for Silver and Gold data quality checks. |
| `Docs/` | Layer documentation and the Gold data catalog. |
| `Images/` | Data architecture, flow, integration, and model diagrams. |

## Documentation

- [Bronze Layer](Docs/bronze.md)
- [Silver Layer](Docs/silver.md)
- [Gold Layer](Docs/gold.md)
- [Gold Data Catalog](Docs/data_catalog.md)

## Technology Stack

- **SQL Server:** Database management and data warehouse development.
- **Visual Studio Code:** SQL development environment.
- **MSSQL Extension:** SQL Server connectivity within VS Code.
- **Docker:** Containerized SQL Server environment.
- **CSV:** Source data format.
- **Git & GitHub:** Version control and project documentation.

## About Me

Hi! I'm **Fajri Arbiantoro**, an aspiring Data Analyst with an academic background in International Business Management.

My interest lies in combining business knowledge with data analytics to uncover insights and support better decision-making.

I'm currently developing my technical and analytical skills through structured learning, hands-on projects, and practical exercises, with a focus on SQL, Python, and data analytics.

This repository is part of my learning journey, where I document my progress, challenges, and practical experience in building data solutions.

I'm always open to learning opportunities, collaboration, and connecting with people in the data analytics community.

### Connect with Me

- **GitHub:** [Fajri-Arbiantoro](https://github.com/Fajri-Arbiantoro)
- **LinkedIn:** [Fajri Arbiantoro](https://www.linkedin.com/in/fajri-arbiantoro-635375247/)
