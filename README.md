# Data Modelling Analysis

This project is a data pipeline for sales data analysis. It extracts data from a CSV file, loads it into a MySQL database, and performs data modeling to normalize the data into dimensional tables.

## Features

- **Data Extraction**: Loads sales data from `Sales.csv` using pandas.
- **Database Loading**: Inserts data into MySQL database using SQLAlchemy.
- **Data Modeling**: SQL scripts to create normalized tables (dim_customer, dim_product, dim_region, fact_sales).
- **Logging**: Comprehensive logging to `logs/pipeline.log`.
- **Dashboard**: Sample dashboard images in `Dashboard Images/` folder.

## Prerequisites

- Python 3.x
- MySQL database
- Required Python packages: pandas, sqlalchemy, pymysql, python-dotenv

## Setup

1. Clone the repository.
2. Install dependencies: `pip install pandas sqlalchemy pymysql python-dotenv`
3. Create a `.env` file with your MySQL credentials:
   ```
   DB_USER=your_username
   DB_PASSWORD=your_password
   DB_HOST=localhost
   DB_NAME=sales_pipeline
   ```
4. Download `Sales.csv` from (https://www.kaggle.com/datasets/vivek468/superstore-dataset-final) and place it in the project root.
5. Run the pipeline: `python main.py`
6. Execute the SQL scripts in `Data Modelling.sql` to create normalized tables.

## Dashboard

The `Dashboard Images/` folder contains visualizations:
- `Category and Region.png`: Analysis by category and region.
- `Customer.png`: Customer-related insights.

## Notes

- Ensure MySQL is running and the database `sales_pipeline` exists.
- The pipeline replaces the `sales` table if it exists.
- Logs are stored in `logs/` folder.

## Data Modeling & Architecture

To optimize the analytical performance of the sales pipeline, the raw dataset was transformed from a flat file into a Star Schema configuration. This design reduces data redundancy and improves query execution time for complex business reporting.

### 1. Dimensional Design
The architecture consists of four descriptive dimensions and one central fact table:

dim_customer: Normalizes customer attributes (Name, Segment) and assigns a unique Customer_key for historical tracking.

dim_product: Categorizes 1.85K unique products into 17 distinct categories, optimizing filter performance in Power BI.

dim_region: Flattens geographic data (City, State, Region) into a single lookup table to simplify regional revenue analysis.

dim_date: A dedicated time-dimension table that allows for granular time-series analysis (Year, Month, Day) without repetitive date parsing.

### 2. The Fact Table (fact_sales)
The central fact_sales table acts as the "Single Source of Truth." It stores quantitative metrics and links to dimensions via Foreign Keys:

Metrics: Sales ($2.39M), Quantity (39K), Discount, and Profit ($299.63K).

Relational Integrity: Uses JOIN logic to connect all keys (customer_key, product_key, etc.) ensuring that every transaction is perfectly mapped to its descriptive attributes.

### 3. SQL Design Principles Applied

Deduplication: Utilized Common Table Expressions (CTEs) and DISTINCT logic to ensure no duplicate entities exist in dimension tables.

Data Integrity: Implemented COALESCE functions to handle potential null values, replacing them with "UNKNOWN" to maintain report accuracy.

Primary Key Generation: Used ROW_NUMBER() OVER(ORDER BY ...) to generate surrogate keys, which is a standard practice in professional Data Warehousing.

## Executive Summary: Sales & Revenue Intelligence

"This end-to-end pipeline transforms raw transaction data into actionable business intelligence, revealing a total revenue of $2.39M and a healthy profit margin of 12.5% ($299.63K). The analysis focuses on identifying high-value regions and product level profitability to optimize resource allocation."

### 1. Regional Profitability & Growth Drivers
Geographic Performance: California and New York are the primary revenue engines, contributing $82K and $76K in total profit respectively.

Market Concentration: The top three states (California, New York, and Washington) account for a significant portion of the total profit, suggesting a concentrated customer base in coastal hubs.

Expansion Opportunities: Mid-tier states like Michigan and Indiana show positive profit trends ($19K+ each), representing stable markets for targeted marketing campaigns.

### 2. Product & Category Performance
High-Margin Leaders: Copiers and Accessories are the top-performing categories by profit, demonstrating high customer demand and efficient pricing strategies.

Loss-Leader Analysis: The Tables sub-category shows a negative profit trend ($20K loss), indicating a need to re-evaluate supply chain costs or pricing models for this specific segment.

Inventory Efficiency: With 1.85K unique products across 17 categories, the data suggests a diverse portfolio where high-volume items (Phones and Binders) drive consistent cash flow.

### 3. Customer Segmentation & Behavior
Segment Dominance: The Consumer segment drives over 50.91% of total sales, followed by the Corporate segment at 30.32%.

Customer Loyalty: Top individual customers, such as Sean Miller ($25.1K in sales), represent high-value accounts that could be targeted for loyalty programs or premium fintech services.

Volume vs. Value: While the pipeline processed 5.009K orders, the average order value and discount rates (managed in the SQL fact_sales table) are key levers for increasing future margins.

### 4. Technical & Engineering Achievements
Star Schema Optimization: Implemented a robust Star Schema (1 Fact table, 4 Dimension tables) to reduce data redundancy and improve query execution time for business reporting.

ETL Integrity: Developed a Python-based ETL pipeline with integrated logging and environment-based security, ensuring a production-ready approach to data ingestion.

Data Quality: Utilized SQL window functions and deduplication logic (COALESCE, ROW_NUMBER()) to handle missing values and ensure a "Single Source of Truth."

