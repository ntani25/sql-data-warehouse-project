/*
===============================================================================
Stored Procedure: Load Silver Layer (Bronze -> Silver)
===============================================================================
Script Purpose:
    This stored procedure performs the ETL (Extract, Transform, Load) process to 
    populate the 'dw_silver' schema tables from the 'dw_bronze' schema.
	Actions Performed:
		- Truncates Silver tables.
		- Inserts transformed and cleansed data from Bronze into Silver tables.
		
Parameters:
    None. 
	  This stored procedure does not accept any parameters or return any values.

Usage Example:
    CALL dw_silver.load_silver();
===============================================================================
*/
  
DELIMITER //

DROP PROCEDURE IF EXISTS dw_silver.load_silver //

CREATE PROCEDURE dw_silver.load_silver()
BEGIN
	DECLARE start_time DATETIME; 
	DECLARE end_time DATETIME; 
	DECLARE batch_start_time DATETIME; 
	DECLARE batch_end_time DATETIME;

	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		GET DIAGNOSTICS CONDITION 1 @sqlstate = RETURNED_SQLSTATE, @errno = MYSQL_ERRNO, @text = MESSAGE_TEXT;
		SELECT '==========================================================' AS log_output;
        SELECT 'ERROR OCCURRED DURING LOADING SILVER LAYER' AS log_output;
        SELECT CONCAT('Error Code: ', @errno, ' | Message: ', @text) AS log_output;
        SELECT '==========================================================' AS log_output;
    END; 
    
	SET batch_start_time = NOW();
	SELECT '==========================================================' AS log_output;
	SELECT 'Loading Silver Layer' AS log_output;
	SELECT '==========================================================' AS log_output;

	SELECT '----------------------------------------------------------' AS log_output;
	SELECT 'Loading CRM Tables' AS log_output;
	SELECT '----------------------------------------------------------' AS log_output;

	-- Loading dw_sliver.crm_cust_info
	SET start_time = NOW();

	SELECT '>> Truncating Table: dw_silver.crm_cust_info' AS log_output;
	TRUNCATE TABLE dw_silver.crm_cust_info; 
	SELECT '>> Inserting Data into: dw_silver.crm_cust_info' AS log_output;
	INSERT INTO dw_silver.crm_cust_info (
		cst_id,
		cst_key,
		cst_firstname,
		cst_lastname,
		cst_marital_status,
		cst_gndr,
		cst_create_date
	)
	SELECT
		cst_id,
		cst_key,
		TRIM(cst_firstname) AS cst_firstname,
		TRIM(cst_lastname) AS cst_lastname,
		CASE WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
			WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
			ELSE 'n/a'
		END cst_marital_status,
		CASE WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
			WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
			ELSE 'n/a'
		END cst_gndr,
		cst_create_date
		FROM (
		SELECT
		*,
		ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS flag_last
	FROM 
	dw_bronze.crm_cust_info
	)t WHERE flag_last = 1 AND cst_id != 0
	;

	SET end_time = NOW();
    SELECT CONCAT('>> Load Duration: ', TIMESTAMPDIFF(SECOND, start_time, end_time), ' seconds') AS log_output;
	SELECT '>> --------------------' AS log_output;
    
	-- Loading dw_silver.crm_prd_info
	SET start_time = NOW();
	SELECT '>> Truncating Table: dw_silver.crm_prd_info' AS log_output;
	TRUNCATE TABLE dw_silver.crm_prd_info; 
    
	SELECT '>> Inserting Data into: dw_silver.crm_prd_info' AS log_output;
	INSERT INTO dw_silver.crm_prd_info(
		prd_id,
		cat_id,
		prd_key,
		prd_nm,
		prd_cost,
		prd_line,
		prd_start_dt,
		prd_end_dt
	)
	SELECT
		prd_id,
		REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') AS cat_id,
		SUBSTRING(prd_key, 7, LENGTH(prd_key)) AS prd_key,
		prd_nm,
		prd_cost,
		CASE UPPER(TRIM(prd_line)) 
			WHEN 'M' THEN 'Mountain'
			WHEN 'R' THEN 'Road'
			WHEN 'S' THEN 'Other Sales'
			WHEN 'T' THEN 'Touring'
			ELSE 'n/a'
		END AS prd_line,
		CAST(prd_start_dt AS DATE) AS prd_start_dt,
		CAST(DATE_SUB(
		LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt), 
		INTERVAL 1 DAY) AS DATE) AS prd_end_dt
	FROM
	dw_bronze.crm_prd_info
	;

	SET end_time = NOW();
    SELECT CONCAT('>> Load Duration: ', TIMESTAMPDIFF(SECOND, start_time, end_time), ' seconds') AS log_output;
	SELECT '>> --------------------' AS log_output;
    
	-- Loading dw_silver.crm_sales_details
	SET start_time = NOW();    
	SELECT '>> Truncating Table: dw_silVer.crm_sales_details' AS log_output;
	TRUNCATE TABLE dw_silver.crm_sales_details; 
	SELECT '>> Inserting Data into: dw_silVer.crm_sales_details' AS log_output;
	INSERT INTO dw_silver.crm_sales_details(
		sls_ord_num,
		sls_prd_key,
		sls_cust_id,
		sls_order_dt,
		sls_ship_dt,
		sls_due_dt,
		sls_sales,
		sls_quantity,
		sls_price
	)
	SELECT
		sls_ord_num,
		sls_prd_key,
		sls_cust_id,
		CASE WHEN sls_order_dt = 0 OR LENGTH(sls_order_dt) != 8 THEN NULL
			ELSE CAST(CAST(sls_order_dt AS CHAR) AS DATE)
		END AS sls_order_date,
		CASE WHEN sls_ship_dt = 0 OR LENGTH(sls_ship_dt) != 8 THEN NULL
			ELSE CAST(CAST(sls_ship_dt AS CHAR) AS DATE)
		END AS sls_ship_dt,
		CASE WHEN sls_due_dt = 0 OR LENGTH(sls_due_dt) != 8 THEN NULL
			ELSE CAST(CAST(sls_due_dt AS CHAR) AS DATE)
		END AS sls_due_dt,
		CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR (sls_price > 0 AND sls_sales != sls_quantity * ABS(sls_price))
			THEN sls_quantity * ABS(sls_price)
			ELSE sls_sales
		END AS sls_sales,
		sls_quantity,
		CASE WHEN sls_price <= 0
			THEN sls_sales / NULLIF(sls_quantity, 0)
			ELSE sls_price 
		END AS sls_price
	FROM
	dw_bronze.crm_sales_details
	;

	SET end_time = NOW();
    SELECT CONCAT('>> Load Duration: ', TIMESTAMPDIFF(SECOND, start_time, end_time), ' seconds') AS log_output;
	SELECT '>> --------------------' AS log_output;
    
	SELECT '----------------------------------------------------------' AS log_output;
	SELECT 'Loading ERP Tables' AS log_output;
	SELECT '----------------------------------------------------------' AS log_output;

	-- Loading dw_silver.erp_cust_az12
	SET start_time = NOW();    
	SELECT '>> Truncating Table: dw_silver.erp_cust_az12' AS log_output;
	TRUNCATE TABLE dw_silver.erp_cust_az12; 
	SELECT '>> Inserting Data into: dw_silver.erp_cust_az12' AS log_output;
	INSERT INTO dw_silver.erp_cust_az12(
		cid,
		bdate,
		gen
	)
	SELECT
		CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LENGTH(cid))
			ELSE cid
		END AS cid,
		CASE WHEN bdate > current_date() THEN null
			ELSE bdate
		END AS bdate,
		CASE WHEN UPPER(TRIM(REPLACE(REPLACE(gen, '\r', ''), '\n', ''))) IN ('F', 'FEMALE') THEN 'Female'
			WHEN UPPER(TRIM(REPLACE(REPLACE(gen, '\r', ''), '\n', ''))) IN ('M', 'MALE') THEN 'Male'
			ELSE 'n/a'
		END AS gen
	FROM
	dw_bronze.erp_cust_az12
	;

	SET end_time = NOW();
	SELECT CONCAT('>> Load Duration: ', TIMESTAMPDIFF(SECOND, start_time, end_time), ' seconds') AS log_output;
	SELECT '>> --------------------' AS log_output;
    
	-- Loading dw_silver.erp_loc_a101
	SET start_time = NOW();    
	SELECT '>> Truncating Table: dw_silver.erp_loc_a101' AS log_output;
	TRUNCATE TABLE dw_silver.erp_loc_a101; 
	SELECT '>> Inserting Data into: dw_silver.erp_loc_a101' AS log_output;
	INSERT INTO dw_silver.erp_loc_a101(
		cid,
		cntry
	)
	SELECT
		REPLACE(cid, '-', '') cid,
		CASE WHEN TRIM(REPLACE(REPLACE(cntry, '\r', ''), '\n', '')) = 'DE' THEN 'Germany'
			WHEN TRIM(REPLACE(REPLACE(cntry, '\r', ''), '\n', '')) IN ('US', 'USA') THEN 'United States'
			WHEN TRIM(REPLACE(REPLACE(cntry, '\r', ''), '\n', '')) = '' OR cntry IS NULL THEN 'n/a'
			ELSE TRIM(REPLACE(REPLACE(cntry, '\r', ''), '\n', ''))
		END AS cntry
	FROM
	dw_bronze.erp_loc_a101
	;

	SET end_time = NOW();
	SELECT CONCAT('>> Load Duration: ', TIMESTAMPDIFF(SECOND, start_time, end_time), ' seconds') AS log_output;
	SELECT '>> --------------------' AS log_output;
    
	-- Loading dw_silver.erp_px_cat_g1v2
	SET start_time = NOW();
	SELECT '>> Truncating Table: dw_silver.erp_px_cat_g1v2' AS log_output;
	TRUNCATE TABLE dw_silver.erp_px_cat_g1v2; 
	SELECT '>> Inserting Data into: dw_silver.erp_px_cat_g1v2' AS log_output;
	INSERT INTO dw_silver.erp_px_cat_g1v2(
		id,
		cat,
		subcat,
		maintenance
	)
	SELECT
		id,
		cat,
		subcat,
		maintenance
	FROM
	dw_bronze.erp_px_cat_g1v2
	;
	SET end_time = NOW();
	SELECT CONCAT('>> Load Duration: ', TIMESTAMPDIFF(SECOND, start_time, end_time), ' seconds') AS log_output;
	SELECT '>> --------------------' AS log_output;
    
	SET batch_end_time = NOW();
    SELECT '==========================================================' AS log_output;
    SELECT 'Loading Silver Layer is Completed' AS log_output;
    SELECT CONCAT('   - Total Load Duration: ', TIMESTAMPDIFF(SECOND, batch_start_time, batch_end_time), ' seconds') AS log_output;
    SELECT '==========================================================' AS log_output;

END //

DELIMITER ;
