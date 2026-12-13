/*
=================================================================================
Quality Checks
=================================================================================
Script Purpose:
  This script performs various quality checks for data consistency, accuracy,
  and standardization across the 'silver' schemas. It includes checks for:
  - Null or duplicate primary keys.
  - Unwanted spaces in string fields.
  - Data standardization and consistency.
  - Invalid date ranges and orders.
  - Data consistency between related fields.

Usage Notes:
  - RUn these chacks after loading data to SIlver Layer.
  - Investigate and resolve any discrepancies found during the checks.
================================================================================
*/

-- =======================================================================
-- Checking 'sdw_silver.crm_cust_info'
-- =======================================================================
-- Check for Nulls or Duplicates in Primary Key
-- Expectation: No Result

select 
cst_id,
count(*)
from crm_cust_info
group by cst_id
having count(*) > 1 OR cst_id is null
;

-- Check for unwanted spaces
-- Expectation: no results

select
cst_firstname
from
crm_cust_info
where cst_firstname != trim(cst_firstname)
;

-- Data Standardization & COnsistency

SELECT
DISTINCT(cst_gndr)
FROM
crm_cust_info
;

-- =========================================================================
-- Checking 'dw_silver.crm_prd_info'
-- =========================================================================

-- Check for Nulls or Duplicates in Primary Key
-- Expectation: No Result

select 
prd_id,
count(*)
from crm_prd_info
group by prd_id
having count(*) > 1 OR prd_id is null
;

-- Check for unwanted spaces
-- Expectation: no results

select
prd_nm
from
crm_prd_info
where prd_nm != trim(prd_nm)
;

-- Check for NULLS or Negative Numbers
-- Expectation: No Results

SELECT
prd_cost
FROM
crm_prd_info
WHERE prd_cost< 0 OR prd_cost IS NULL
;

-- Data Standardization & COnsistency

SELECT
DISTINCT(prd_line)
FROM
crm_prd_info
;

-- CHeck for Invalid Order Dates
SELECT
*
FROM
crm_prd_info
WHERE prd_end_dt < prd_start_dt
;

-- Testing lead function
SELECT
prd_id,
prd_key,
prd_nm,
prd_start_dt,
prd_end_dt,
DATE_SUB(
LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt), 
INTERVAL 1 DAY) AS prd_end_dt_test
FROM
crm_prd_info
WHERE prd_key IN ('AC-HE-HL-U509-R', 'AC-HE-HL-U509')
;

-- =========================================================================
-- Checking 'dw_silve.crm_sales_details'
-- =========================================================================

-- Check for invalid dates
-- Expectation: No Invalid Dates
SELECT
NULLIF(sls_due_dt,0) sls_due_dt
FROM 
crm_sales_details
WHERE sls_due_dt <= 0  
OR LENGTH(sls_due_dt) != 8 
OR sls_due_dt > 20500101 
OR sls_due_dt < 19000101
;

-- Check for invalid date orders (Order Date > Shipping/Due Dates)
-- Expectation: No Results

SELECT 
*
FROM
crm_sales_details
WHERE sls_order_dt > sls_ship_dt
OR sls_order_dt > sls_due_dt 
;

-- Check Data Consistency: Between Sales, Quantity, and Price
-- >> Sales = Quantity* Price
-- >> Values must not be NULL, zero, or negative

SELECT DISTINCT
sls_sales,
sls_quantity,
sls_price
FROM
crm_sales_details
WHERE sls_sales != sls_quantity * sls_price
OR sls_sales IS NULL OR sls_quantity IS NULL OR sls_quantity IS NULL
OR sls_sales <= 0 OR sls_quantity <= 0 OR sls_quantity <= 0
ORDER BY sls_sales, sls_quantity, sls_price
;

-- =========================================================================
-- Checking 'silver.erp_cust_az12'
-- =========================================================================
-- Identify Out-of-Range Dates
-- Expectation: Birthdates between 1924-01-01 and Today

SELECT DISTINCT
bdate
FROM dw_silver.erp_cust_az12
WHERE bdate < '1924-01-01'OR bdate > CURRENT_DATE()
;

-- Data Standardization & Consistency
SELECT DISTINCT 
gen
FROM
dw_silver.erp_cust_az12
;


-- =======================================================================================
-- Checking 'Silver.erp_loc_a101'
-- =======================================================================================
-- Data Standardization & Consistency

SELECT DISTINCT cntry
FROM
dw_bronze.erp_loc_a101
ORDER BY cntry
;

-- ======================================================================================
-- Checking 'silver.erp_px_cat_g1v2'
-- ======================================================================================
-- Check for unwanted spaces
-- Expectation: No Results
SELECT
*
FROM 
dw_bronze.erp_px_cat_g1v2
WHERE cat != TRIM(cat) OR subcat != TRIM(subcat) OR maintenance != TRIM(maintenance)
;

-- Check Standardization & Consistency

SELECT DISTINCT
maintenance
FROM dw_bronze.erp_px_cat_g1v2
;
