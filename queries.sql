Group 4 Project SSMS Queries

Rishi - SSMS Queries 
/* =====================================================
   STEP 1 — USE DATABASE
===================================================== */
USE CRM_Rishi;
GO


/* =====================================================
   STEP 2 — CREATE STAGING TABLES
   (All columns stored as TEXT for raw data)
===================================================== */

CREATE TABLE stg_accounts (
    account VARCHAR(255),
    sector VARCHAR(100),
    year_established VARCHAR(50),
    revenue VARCHAR(50),
    employees VARCHAR(50),
    office_location VARCHAR(100),
    subsidiary_of VARCHAR(255)
);

CREATE TABLE stg_products (
    product VARCHAR(100),
    series VARCHAR(100),
    sales_price VARCHAR(50)
);

CREATE TABLE stg_sales_teams (
    sales_agent VARCHAR(100),
    manager VARCHAR(100),
    regional_office VARCHAR(100)
);

CREATE TABLE stg_sales_pipeline (
    opportunity_id VARCHAR(50),
    sales_agent VARCHAR(100),
    product VARCHAR(100),
    account VARCHAR(255),
    deal_stage VARCHAR(50),
    engage_date VARCHAR(50),
    close_date VARCHAR(50),
    close_value VARCHAR(50)
);


/* =====================================================
   STEP 3 — CREATE FINAL DIMENSION TABLES
===================================================== */

CREATE TABLE Accounts (
    account VARCHAR(255) PRIMARY KEY,
    sector VARCHAR(100),
    year_established INT,
    revenue DECIMAL(18,2),
    employees INT,
    office_location VARCHAR(100),
    subsidiary_of VARCHAR(255)
);

CREATE TABLE Products (
    product VARCHAR(100) PRIMARY KEY,
    series VARCHAR(100),
    sales_price DECIMAL(18,2)
);

CREATE TABLE SalesTeams (
    sales_agent VARCHAR(100) PRIMARY KEY,
    manager VARCHAR(100),
    regional_office VARCHAR(100)
);


/* =====================================================
   STEP 4 — CREATE FACT TABLE
===================================================== */

CREATE TABLE SalesPipeline (
    opportunity_id VARCHAR(50) PRIMARY KEY,
    sales_agent VARCHAR(100),
    product VARCHAR(100),
    account VARCHAR(255),
    deal_stage VARCHAR(50),
    engage_date DATE,
    close_date DATE,
    close_value DECIMAL(18,2),

    FOREIGN KEY (sales_agent) REFERENCES SalesTeams(sales_agent),
    FOREIGN KEY (product) REFERENCES Products(product),
    FOREIGN KEY (account) REFERENCES Accounts(account)
);


/* =====================================================
   STEP 5 — CREATE DATE DIMENSION
===================================================== */

CREATE TABLE DimDate (
    date_key INT PRIMARY KEY,
    full_date DATE,
    year INT,
    quarter INT,
    month INT,
    month_name VARCHAR(20)
);


/* =====================================================
   STEP 6 — VERIFY STAGING DATA
===================================================== */

SELECT * FROM stg_accounts;
SELECT * FROM stg_products;
SELECT * FROM stg_sales_teams;
SELECT * FROM stg_sales_pipeline;


/* =====================================================
   STEP 7 — STAGING ROW COUNTS
===================================================== */

SELECT COUNT(*) AS stg_accounts_count FROM stg_accounts;
SELECT COUNT(*) AS stg_products_count FROM stg_products;
SELECT COUNT(*) AS stg_sales_teams_count FROM stg_sales_teams;
SELECT COUNT(*) AS stg_sales_pipeline_count FROM stg_sales_pipeline;


/* =====================================================
   STEP 8 — CLEAN FINAL TABLES
===================================================== */

DELETE FROM SalesPipeline;
DELETE FROM Accounts;
DELETE FROM Products;
DELETE FROM SalesTeams;
GO


/* =====================================================
   STEP 9 — LOAD ACCOUNTS
===================================================== */

INSERT INTO Accounts (account, sector, year_established, revenue, employees, office_location, subsidiary_of)
SELECT
    LTRIM(RTRIM(account)),
    LTRIM(RTRIM(sector)),
    TRY_CAST(year_established AS INT),
    TRY_CAST(revenue AS DECIMAL(18,2)),
    TRY_CAST(employees AS INT),
    LTRIM(RTRIM(office_location)),
    NULLIF(LTRIM(RTRIM(subsidiary_of)), '')
FROM stg_accounts;
GO


/* =====================================================
   STEP 10 — LOAD PRODUCTS
===================================================== */

INSERT INTO Products (product, series, sales_price)
SELECT
    LTRIM(RTRIM(product)),
    LTRIM(RTRIM(series)),
    TRY_CAST(sales_price AS DECIMAL(18,2))
FROM stg_products;
GO


/* =====================================================
   STEP 11 — LOAD SALES TEAMS
===================================================== */

INSERT INTO SalesTeams (sales_agent, manager, regional_office)
SELECT
    LTRIM(RTRIM(sales_agent)),
    LTRIM(RTRIM(manager)),
    LTRIM(RTRIM(regional_office))
FROM stg_sales_teams;
GO


/* =====================================================
   STEP 12 — LOAD SALES PIPELINE (FACT TABLE)
===================================================== */

INSERT INTO SalesPipeline (opportunity_id, sales_agent, product, account, deal_stage, engage_date, close_date, close_value)
SELECT
    LTRIM(RTRIM(opportunity_id)),
    LTRIM(RTRIM(sales_agent)),
    LTRIM(RTRIM(product)),
    LTRIM(RTRIM(account)),
    LTRIM(RTRIM(deal_stage)),
    TRY_CAST(engage_date AS DATE),
    TRY_CAST(close_date AS DATE),
    TRY_CAST(close_value AS DECIMAL(18,2))
FROM stg_sales_pipeline
WHERE LTRIM(RTRIM(sales_agent)) IN (SELECT sales_agent FROM SalesTeams)
  AND LTRIM(RTRIM(product)) IN (SELECT product FROM Products)
  AND LTRIM(RTRIM(account)) IN (SELECT account FROM Accounts);
GO


/* =====================================================
   STEP 13 — FINAL TABLE COUNTS
===================================================== */

SELECT COUNT(*) AS Accounts_Count FROM Accounts;
SELECT COUNT(*) AS Products_Count FROM Products;
SELECT COUNT(*) AS SalesTeams_Count FROM SalesTeams;
SELECT COUNT(*) AS SalesPipeline_Count FROM SalesPipeline;


/* =====================================================
   STEP 14 — DATA QUALITY CHECK
===================================================== */

SELECT COUNT(*) AS Missing_Agent
FROM stg_sales_pipeline
WHERE LTRIM(RTRIM(sales_agent)) NOT IN (SELECT sales_agent FROM SalesTeams);

SELECT COUNT(*) AS Missing_Product
FROM stg_sales_pipeline
WHERE LTRIM(RTRIM(product)) NOT IN (SELECT product FROM Products);

SELECT COUNT(*) AS Missing_Account
FROM stg_sales_pipeline
WHERE LTRIM(RTRIM(account)) NOT IN (SELECT account FROM Accounts);

SELECT COUNT(*) AS Total_Staging_Rows FROM stg_sales_pipeline;
SELECT COUNT(*) AS Total_Final_Rows FROM SalesPipeline;


/* =====================================================
   STEP 15 — BUILD DIMDATE
===================================================== */

DELETE FROM DimDate;
GO

INSERT INTO DimDate (date_key, full_date, year, quarter, month, month_name)
SELECT DISTINCT
    CAST(CONVERT(VARCHAR(8), d.full_date, 112) AS INT),
    d.full_date,
    YEAR(d.full_date),
    DATEPART(QUARTER, d.full_date),
    MONTH(d.full_date),
    DATENAME(MONTH, d.full_date)
FROM (
    SELECT engage_date AS full_date FROM SalesPipeline WHERE engage_date IS NOT NULL
    UNION
    SELECT close_date AS full_date FROM SalesPipeline WHERE close_date IS NOT NULL
) d
ORDER BY d.full_date;
GO


/* =====================================================
   STEP 16 — VERIFY DIMDATE
===================================================== */

SELECT * FROM DimDate;
SELECT COUNT(*) AS DimDate_Count FROM DimDate;



Jebby James SQL Queries 

-- Create staging table to store raw account data
CREATE TABLE stg_accounts (
    account NVARCHAR(100),
    sector NVARCHAR(100),
    year_established INT,
    revenue FLOAT,
    employees INT,
    office_location NVARCHAR(100),
    subsidiary_of NVARCHAR(100)
);

-- Create staging table to store raw product data
CREATE TABLE stg_products (
    product NVARCHAR(100),
    series NVARCHAR(100),
    sales_price FLOAT
);

-- Create staging table to store raw sales team data
CREATE TABLE stg_sales_teams (
    sales_agent NVARCHAR(100),
    manager NVARCHAR(100),
    regional_office NVARCHAR(100)
);

-- Create staging table to store raw sales pipeline data
CREATE TABLE stg_sales_pipeline (
    opportunity_id NVARCHAR(100),
    sales_agent NVARCHAR(100),
    product NVARCHAR(100),
    account NVARCHAR(100),
    deal_stage NVARCHAR(100),
    engage_date DATE,
    close_date DATE,
    deal_value FLOAT
);

-- Check all staging tables created successfully
SELECT TABLE_NAME 
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME LIKE 'stg_%';

-- Ensure account column has correct data type
ALTER TABLE stg_accounts
ALTER COLUMN account NVARCHAR(100);

-- Ensure sector column has correct data type
ALTER TABLE stg_accounts
ALTER COLUMN sector NVARCHAR(100);

-- Ensure office_location column has correct data type
ALTER TABLE stg_accounts
ALTER COLUMN office_location NVARCHAR(100);

-- Ensure subsidiary_of column has correct data type
ALTER TABLE stg_accounts
ALTER COLUMN subsidiary_of NVARCHAR(100);


/* =====================================================
   STEP 0: USE DATABASE
   ===================================================== */

-- Select the CRM_Sales database to work in
USE CRM_Sales;
GO


/* =====================================================
   STEP 1: CLEAR OLD DATA (IMPORTANT TO AVOID DUPLICATES)
   ===================================================== */

-- Remove existing data from fact table
DELETE FROM SalesPipeline;

-- Remove existing data from Accounts dimension
DELETE FROM Accounts;

-- Remove existing data from Products dimension
DELETE FROM Products;

-- Remove existing data from SalesTeams dimension
DELETE FROM SalesTeams;
GO


/* =====================================================
   STEP 2: INSERT UNIQUE DATA INTO DIMENSION TABLES
   ===================================================== */

-- Insert distinct account records into Accounts table
INSERT INTO Accounts
SELECT DISTINCT
    account AS AccountID,
    sector AS Sector,
    year_established AS YearEstablished,
    revenue AS Revenue,
    employees AS Employees,
    office_location AS OfficeLocation,
    subsidiary_of AS SubsidiaryOf
FROM stg_accounts;


-- Insert distinct product records into Products table
INSERT INTO Products
SELECT DISTINCT
    product AS ProductID,
    series AS Series,
    sales_price AS SalesPrice
FROM stg_products;


-- Insert distinct sales team records into SalesTeams table
INSERT INTO SalesTeams
SELECT DISTINCT
    sales_agent AS SalesAgent,
    manager AS Manager,
    regional_office AS RegionalOffice
FROM stg_sales_teams;

GO


/* =====================================================
   STEP 3: INSERT DATA INTO FACT TABLE (WITH DERIVED FIELDS)
   ===================================================== */

-- Insert cleaned and transformed data into SalesPipeline fact table
INSERT INTO SalesPipeline
SELECT DISTINCT
    sp.opportunity_id AS OpportunityID,
    sp.sales_agent AS SalesAgent,
    sp.product AS ProductID,
    sp.account AS AccountID,
    sp.deal_stage AS DealStage,
    sp.engage_date AS EngageDate,
    sp.close_date AS CloseDate,
    sp.close_value AS CloseValue,

    -- Flag deals that are won
    CASE 
        WHEN sp.deal_stage = 'Won' THEN 1
        ELSE 0
    END AS WinFlag,

    -- Calculate number of days taken to close deal
    CASE 
        WHEN sp.engage_date IS NOT NULL AND sp.close_date IS NOT NULL 
        THEN DATEDIFF(DAY, sp.engage_date, sp.close_date)
        ELSE NULL
    END AS DealDuration

FROM stg_sales_pipeline sp

-- Join with Accounts to ensure valid account reference
INNER JOIN Accounts a ON sp.account = a.AccountID

-- Join with Products to ensure valid product reference
INNER JOIN Products p ON sp.product = p.ProductID

-- Join with SalesTeams to ensure valid sales agent reference
INNER JOIN SalesTeams s ON sp.sales_agent = s.SalesAgent;


/* =====================================================
   STEP 4: VERIFY DATA LOADED CORRECTLY
   ===================================================== */

-- Count total records in Accounts table
SELECT COUNT(*) AS Total_Accounts FROM Accounts;

-- Count total records in Products table
SELECT COUNT(*) AS Total_Products FROM Products;

-- Count total records in SalesTeams table
SELECT COUNT(*) AS Total_SalesTeams FROM SalesTeams;

-- Count total records in SalesPipeline table
SELECT COUNT(*) AS Total_SalesPipeline FROM SalesPipeline;

-- Preview first 10 rows of SalesPipeline
SELECT TOP 10 * FROM SalesPipeline;

GO


/* =====================================================
   STEP 5: ADD FOREIGN KEY RELATIONSHIPS (OPTIONAL)
   ===================================================== */

-- Add foreign key linking SalesPipeline to Accounts
ALTER TABLE SalesPipeline
ADD CONSTRAINT FK_Account
FOREIGN KEY (AccountID) REFERENCES Accounts(AccountID);

-- Add foreign key linking SalesPipeline to Products
ALTER TABLE SalesPipeline
ADD CONSTRAINT FK_Product
FOREIGN KEY (ProductID) REFERENCES Products(ProductID);

-- Add foreign key linking SalesPipeline to SalesTeams
ALTER TABLE SalesPipeline
ADD CONSTRAINT FK_SalesAgent
FOREIGN KEY (SalesAgent) REFERENCES SalesTeams(SalesAgent);

GO


-- Verify required tables exist
SELECT TABLE_NAME 
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME IN ('Accounts','Products','SalesTeams','SalesPipeline');

-- Get record count for Accounts
SELECT COUNT(*) AS Accounts FROM Accounts;

-- Get record count for Products
SELECT COUNT(*) AS Products FROM Products;

-- Get record count for SalesTeams
SELECT COUNT(*) AS SalesTeams FROM SalesTeams;

-- Get record count for SalesPipeline
SELECT COUNT(*) AS SalesPipeline FROM SalesPipeline;

-- Calculate key business metrics from SalesPipeline
SELECT 
    COUNT(*) AS TotalDeals,
    SUM(CloseValue) AS TotalRevenue,
    AVG(DealDuration) AS AvgDuration
FROM SalesPipeline;



Devangbhai Pandit SQL Queries

use CRM_Sales;

CREATE TABLE stg_accounts (
    account NVARCHAR(255),
    sector NVARCHAR(100),
    year_established INT,
    revenue DECIMAL(12,2),
    employees INT,
    office_location NVARCHAR(100),
    subsidiary_of NVARCHAR(255)
);


CREATE TABLE stg_products (
    product NVARCHAR(255),
    series NVARCHAR(100),
    sales_price DECIMAL(12,2)
);

CREATE TABLE stg_sales_teams (
    sales_agent NVARCHAR(255),
    manager NVARCHAR(255),
    regional_office NVARCHAR(100)
);

CREATE TABLE stg_sales_pipeline (
    opportunity_id NVARCHAR(50),
    sales_agent NVARCHAR(255),
    product NVARCHAR(255),
    account NVARCHAR(255),
    deal_stage NVARCHAR(100),
    engage_date DATE,
    close_date DATE,
    close_value NVARCHAR(50)
);

CREATE TABLE dim_account (
    account_id       INT IDENTITY(1,1) PRIMARY KEY,
    account_name     NVARCHAR(255),
    sector           NVARCHAR(100),
    year_established INT,
    revenue          DECIMAL(12,2),
    employees        INT,
    office_location  NVARCHAR(100),
    parent_company   NVARCHAR(255)
);

CREATE TABLE dim_product (
    product_id   INT IDENTITY(1,1) PRIMARY KEY,
    product_name NVARCHAR(255),
    series       NVARCHAR(100),
    sales_price  DECIMAL(12,2)
);

CREATE TABLE dim_sales_team (
    sales_agent_id   INT IDENTITY(1,1) PRIMARY KEY,
    sales_agent_name NVARCHAR(255),
    manager          NVARCHAR(255),
    regional_office  NVARCHAR(100)
);

CREATE TABLE dim_date (
    date_id     INT IDENTITY(1,1) PRIMARY KEY,
    full_date   DATE,
    day         INT,
    month       INT,
    year        INT,
    quarter     INT,
    day_of_week NVARCHAR(20)
);

CREATE TABLE fact_sales (
    fact_id        INT IDENTITY(1,1) PRIMARY KEY,
    opportunity_id NVARCHAR(50),
    account_id     INT,
    product_id     INT,
    sales_agent_id INT,
    deal_stage     NVARCHAR(100),
    engage_date_id INT,
    close_date_id  INT,
    close_value    DECIMAL(18,2),
    days_to_close  INT
);

UPDATE stg_accounts     SET account     = TRIM(account);
UPDATE stg_products     SET product     = TRIM(product),
                            series      = TRIM(series);
UPDATE stg_sales_teams  SET sales_agent = TRIM(sales_agent),
                            manager     = TRIM(manager);
UPDATE stg_sales_pipeline SET 
    product     = TRIM(product),
    sales_agent = TRIM(sales_agent),
    account     = TRIM(account);

INSERT INTO dim_account (
    account_name, sector, year_established,
    revenue, employees, office_location, parent_company
)
SELECT DISTINCT
    TRIM(account),
    TRIM(sector),
    year_established,
    revenue,
    employees,
    TRIM(office_location),
    TRIM(subsidiary_of)
FROM stg_accounts;

-- dim_product
INSERT INTO dim_product (product_name, series, sales_price)
SELECT DISTINCT
    TRIM(product),
    TRIM(series),
    sales_price
FROM stg_products;

-- dim_sales_team
INSERT INTO dim_sales_team (sales_agent_name, manager, regional_office)
SELECT DISTINCT
    TRIM(sales_agent),
    TRIM(manager),
    TRIM(regional_office)
FROM stg_sales_teams;

-- dim_date (2015 to 2030 covers all your CSV dates from 2016)
DECLARE @d DATE = '2015-01-01';
WHILE @d <= '2030-12-31'
BEGIN
    INSERT INTO dim_date (full_date, day, month, year, quarter, day_of_week)
    VALUES (
        @d,
        DAY(@d),
        MONTH(@d),
        YEAR(@d),
        DATEPART(QUARTER, @d),
        DATENAME(WEEKDAY, @d)
    );
    SET @d = DATEADD(DAY, 1, @d);
END;


INSERT INTO fact_sales (
    opportunity_id, account_id, product_id, sales_agent_id,
    deal_stage, engage_date_id, close_date_id,
    close_value, days_to_close
)
SELECT
    s.opportunity_id,
    a.account_id,
    p.product_id,
    t.sales_agent_id,
    s.deal_stage,
    d1.date_id,
    d2.date_id,
    TRY_CAST(s.close_value AS DECIMAL(18,2)),
    CASE
        WHEN s.engage_date IS NOT NULL
         AND s.close_date  IS NOT NULL
        THEN DATEDIFF(DAY, s.engage_date, s.close_date)
        ELSE NULL
    END
FROM      stg_sales_pipeline 
LEFT JOIN dim_account    a  ON TRIM(s.account)     = TRIM(a.account_name)
LEFT JOIN dim_product    p  ON TRIM(s.product)     = TRIM(p.product_name)
LEFT JOIN dim_sales_team t  ON TRIM(s.sales_agent) = TRIM(t.sales_agent_name)
LEFT JOIN dim_date       d1 ON s.engage_date       = d1.full_date
LEFT JOIN dim_date       d2 ON s.close_date        = d2.full_date;

-- Verify
SELECT COUNT(*) AS total_rows FROM fact_sales;

 






