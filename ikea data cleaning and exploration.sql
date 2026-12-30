

CREATE TABLE online_retail_2009_2010 (
    invoice VARCHAR(50),
    stock_code VARCHAR(50),
    description TEXT,
    quantity INT,
    invoice_date VARCHAR(50),
    price VARCHAR(50),
    customer_id INT,
    country VARCHAR(100)
);

CREATE TABLE online_retail_2010_2011 (
    invoice VARCHAR(50),
    stock_code VARCHAR(50),
    description TEXT,
    quantity INT,
    invoice_date VARCHAR(50),
    price VARCHAR(50),
    customer_id INT,
    country VARCHAR(100)
);

-- Checking Rows count after Import
SELECT COUNT(*)
FROM online_retail_2009_2010;


SELECT COUNT(*)
FROM online_retail_2010_2011;


SELECT invoice_date
FROM online_retail_2009_2010
LIMIT 10;

SELECT invoice_date
FROM online_retail_2010_2011
LIMIT 5;

-- Combine both tables and convert types safely
CREATE TABLE retail_combined AS

SELECT
    invoice,
    stock_code,
    description,
    quantity,

    TO_TIMESTAMP(invoice_date, 'DD-MM-YYYY HH24:MI') AS invoice_date,

    price::NUMERIC(10,2) AS price,
    customer_id,
    country,
    '2009-2010' AS source_sheet

FROM online_retail_2009_2010

UNION ALL

SELECT
    invoice,
    stock_code,
    description,
    quantity,

    TO_TIMESTAMP(invoice_date, 'DD-MM-YYYY HH24:MI') AS invoice_date,

    price::NUMERIC(10,2) AS price,
    customer_id,
    country,
    '2010-2011' AS source_sheet

FROM online_retail_2010_2011;


-- CONFIRM THE CONVERSION WORKED CLEANLY

-- Total records
SELECT COUNT(*) AS total_rows
FROM retail_combined;

-- Check missing dates
SELECT COUNT(*) AS failed_dates
FROM retail_combined
WHERE invoice_date IS NULL;

-- Check missing prices
SELECT COUNT(*) AS failed_prices
FROM retail_combined
WHERE price IS NULL;


-- CHECK 1 - MISSING CUSTOMER ID
-- Counts records where Customer ID is NULL
SELECT COUNT(*) AS missing_customer_id
FROM retail_combined
WHERE customer_id IS NULL;


-- CHECK 2 - NEGATIVE OR ZERO QUANTITY
-- Identifies records with zero or negative quantities
SELECT COUNT(*) AS negative_qty
FROM retail_combined
WHERE quantity <= 0;


-- CHECK 3 - MISSING DESCRIPTION
-- Counts records where product description is missing
SELECT COUNT(*) AS missing_description
FROM retail_combined
WHERE description IS NULL;


-- CHECK 4 - EXACT DUPLICATE ROWS
-- Finds records where all selected column values are identical
SELECT
    invoice,
    stock_code,
    description,
    quantity,
    invoice_date,
    price,
    customer_id,
    country,
    COUNT(*) AS exact_dupe_count
FROM retail_combined
GROUP BY
    invoice,
    stock_code,
    description,
    quantity,
    invoice_date,
    price,
    customer_id,
    country
HAVING COUNT(*) > 1;


-- DEDUPLICATE AND PRODUCE THE FINAL CLEANED TABLE

CREATE TABLE retail_cleaned AS
WITH Deduped AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY
                invoice,
                stock_code,
                description,
                quantity,
                invoice_date,
                price,
                customer_id,
                country
            ORDER BY invoice
        ) AS row_num
    FROM retail_combined
)

-- Keep only the first occurrence of each duplicate group
SELECT
    invoice,
    stock_code,
    description,
    quantity,
    invoice_date,
    price,
    customer_id,
    country,
	
    source_sheet
FROM Deduped
WHERE row_num = 1;

--
select count(*) from retail_cleaned;

