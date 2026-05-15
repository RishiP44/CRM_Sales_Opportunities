# CRM Sales Opportunity Analysis 📊

## Overview
This project focuses on building a robust **Data Warehouse** to analyze CRM Sales Opportunities. The objective was to transform raw sales data into actionable business insights using **ETL (Extract, Transform, Load)** processes, **Dimensional Modeling**, and **Power BI Visualization**.

The project covers the entire data lifecycle: from raw staging in SQL Server to a fully functional Star Schema and a comprehensive interactive dashboard.

---

## 🛠️ Tech Stack
- **Database:** Microsoft SQL Server (SSMS)
- **ETL & Data Warehousing:** SQL, T-SQL (Staging, Transformation, Loading)
- **Data Visualization:** Microsoft Power BI
- **Documentation:** Microsoft PowerPoint, PDF Reporting

---

## 🏗️ Project Architecture

### 1. Data Modeling (Star Schema)
The warehouse is designed using a **Star Schema** to optimize query performance and simplify reporting.
- **Fact Table:** `SalesPipeline` (Tracks opportunities, deal stages, close values, and durations).
- **Dimension Tables:**
  - `Dim_Account`: Customer account details (sector, revenue, location).
  - `Dim_Product`: Product catalog and pricing.
  - `Dim_Sales_Team`: Sales agents and management hierarchy.
  - `Dim_Date`: Comprehensive calendar dimension for time-series analysis.

### 2. ETL Process
- **Staging:** Raw data is loaded into staging tables with all columns as `VARCHAR` to ensure zero data loss during initial ingestion.
- **Transformation:** 
  - Data cleaning (trimming whitespace, handling NULLs).
  - Data type casting and validation.
  - Calculation of derived metrics like `DealDuration` and `WinFlag`.
- **Loading:** Cleaned data is inserted into the final Dimension and Fact tables with enforced Referential Integrity (Foreign Keys).

---

## 📈 Key Insights & Dashboard
The **Power BI Dashboard** provides a high-level view of sales performance:
- **Sales Funnel Analysis:** Tracking opportunities through various deal stages.
- **Agent Performance:** Identifying top-performing sales agents and teams.
- **Revenue Trends:** Analyzing revenue by sector and product series.
- **Efficiency Metrics:** Average days to close a deal and win rates.

---

## 📂 Repository Structure
- `queries.sql`: Complete SQL script for database creation, staging, and ETL transformations.
- `Rishi_Dashboard.pbix`: Interactive Power BI dashboard.
- `FINAL PROJECT REPORT_GROUP4.pdf`: Detailed project documentation and methodology.
- `CST8413_Final_Presentation.pptx`: Final project presentation slides.

---

## 🚀 How to Use
1. **Database Setup:** Execute the `queries.sql` script in SQL Server Management Studio to set up the schema.
2. **Dashboard:** Open `Rishi_Dashboard.pbix` in Power BI Desktop to explore the visualizations (ensure data source paths are updated if necessary).
3. **Report:** Refer to the `FINAL PROJECT REPORT` for in-depth analysis and findings.
