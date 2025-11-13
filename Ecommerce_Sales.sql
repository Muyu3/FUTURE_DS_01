CREATE DATABASE ecommerce_sales;

USE ecommerce_sales;

SHOW TABLES;

-- rename our table to Sales
ALTER TABLE `ecommerce_sales`.`year 2009-2010` RENAME TO `ecommerce_sales`.`Sales`;

SET GLOBAL local_infile = 1;

-- confirm which path directory is acceptable when loading data infile
SHOW VARIABLES LIKE 'secure_file_priv';

ALTER TABLE Sales
MODIFY COLUMN Invoice VARCHAR(20) NULL;

ALTER TABLE Sales
MODIFY COLUMN `Customer ID` VARCHAR(20) NULL; -- VARCHAR(20) should be enough, adjust if needed

-- increase connection timeout
SET GLOBAL connect_timeout=600; -- Set to 600 seconds (10 minutes)
SET GLOBAL wait_timeout=600;    -- Set to 600 seconds (10 minutes)
SET GLOBAL interactive_timeout=600; -- Set to 600 seconds (10 minutes)

-- increase network timeouts for large queries
SET GLOBAL net_read_timeout = 600;  -- 10 minutes
SET GLOBAL net_write_timeout = 600; -- 10 minutes

-- increase the max allowed packet size
SET GLOBAL max_allowed_packet = 1073741824; -- Set to 1GB (a very safe, high value)

-- load my data infile
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Year 2009-2010.csv'
INTO TABLE Sales
CHARACTER SET latin1            -- ADD THIS LINE
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- confirm success of our data loading
SELECT * FROM Sales;

-- Exploratory Data Analysis
-- increase connnection time
SET GLOBAL net_read_timeout = 1800; -- Set to 30 minutes (1800 seconds)
SET GLOBAL net_write_timeout = 1800; -- Set to 30 minutes
SET GLOBAL wait_timeout = 1800;
SET GLOBAL interactive_timeout = 1800;

-- check configurations 
SELECT
  @@global.wait_timeout,
  @@global.net_read_timeout,
  @@session.wait_timeout,
  @@session.net_read_timeout;
  
-- identify Duplicates
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY Invoice, StockCode, `Description`, Quantity, InvoiceDate, Price, `Customer ID`, Country) AS row_num
FROM Sales;

-- create a cte to view duplicates
WITH duplicate_cte AS (
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY Invoice, StockCode, `Description`, Quantity, InvoiceDate, Price, `Customer ID`, Country) AS row_num
FROM Sales
)
SELECT *
FROM duplicate_cte
where row_num >1;

-- create a staging table to help remove the duplicates
CREATE TABLE Sales_Staging (
    Invoice             VARCHAR(20)     NULL,
    StockCode           VARCHAR(20)     NULL,
    `Description`       VARCHAR(255)    CHARACTER SET latin1 NULL,
    Quantity            INT             NULL,
    InvoiceDate         DATETIME        NULL,
    Price               DECIMAL(10, 3)  NULL,
    `Customer ID`      VARCHAR(20)             NULL,
    Country             VARCHAR(100)    NULL,
    row_num             INT             
);

ALTER TABLE Sales_Staging
MODIFY COLUMN `Customer ID` VARCHAR(20);

INSERT INTO Sales_Staging (
    Invoice,
    StockCode,
    `Description`,
    Quantity,
    InvoiceDate,
    Price,
    `Customer ID`,
    Country,
    row_num
)
SELECT 
    Invoice,
    StockCode,
    `Description`,
    Quantity,
    STR_TO_DATE(InvoiceDate, '%m/%e/%Y %H:%i') AS InvoiceDate,  -- ✅ Convert format
    Price,
    `Customer ID`,
    Country,
    ROW_NUMBER() OVER (
        PARTITION BY Invoice, StockCode, `Description`, Quantity, InvoiceDate, Price, `Customer ID`, Country
    ) AS row_num
FROM Sales;

SELECT *
FROM Sales_Staging
WHERE row_num>1;

-- delete duploicates
DELETE
FROM Sales_Staging
WHERE row_num>1;

SELECT *
FROM Sales_Staging;


CREATE TABLE Sales_Staging1 (
    Invoice             VARCHAR(20)     NULL,
    StockCode           VARCHAR(20)     NULL,
    `Description`       VARCHAR(255)    CHARACTER SET latin1 NULL,
    Quantity            INT             NULL,
    InvoiceDate         DATETIME        NULL,
    Price               DECIMAL(10, 3)  NULL,
    `Customer ID`      VARCHAR(20)             NULL,
    Country             VARCHAR(100)    NULL,
    row_num             INT             
);
INSERT INTO Sales_Staging1 (
    Invoice,
    StockCode,
    `Description`,
    Quantity,
    InvoiceDate,
    Price,
    `Customer ID`,
    Country,
    row_num
)
SELECT 
    Invoice,
    StockCode,
    `Description`,
    Quantity,
    STR_TO_DATE(InvoiceDate, '%m/%e/%Y %H:%i') AS InvoiceDate,  -- ✅ Convert format
    Price,
    `Customer ID`,
    Country,
    ROW_NUMBER() OVER (
        PARTITION BY Invoice, StockCode, `Description`, Quantity, InvoiceDate, Price, `Customer ID`, Country
    ) AS row_num
FROM Sales;

SELECT DISTINCT *
FROM Sales_Staging;