/*
=========================================================================================================================
Use an External SQL Script: Load Bronze Layer (Source -> Bronze)
=========================================================================================================================
Script Purpose:
  These queries load data into the 'bronze' schema from external CSV files. The queries can be saved in a local script file 
  and ran all at once using your client interface.
  It performs the following actions:
  - Truncates the bronze tables before loading data.
  - Uses the LOAD DATA LOCAL INFILE command to load data from csv Files to bronze tables.

Parameters:
  None.
  This SQL script does not accept any parameters or return any values.
========================================================================================================================
*/
TRUNCATE TABLE crm_cust_info;

LOAD DATA LOCAL INFILE "C:/Users/ntani/OneDrive/Documents/10 docs/sql by Bara/sql-data-warehouse-project/datasets/source_crm/cust_info.csv"
INTO TABLE crm_cust_info
	FIELDS TERMINATED BY ','
	ENCLOSED BY '"'
	LINES TERMINATED BY '\n'
	IGNORE 1 LINES;


TRUNCATE TABLE crm_prd_info; 
        
TRUNCATE TABLE crm_prd_info; 
LOAD DATA LOCAL INFILE "C:/Users/ntani/OneDrive/Documents/10 docs/sql by Bara/sql-data-warehouse-project/datasets/source_crm/prd_info.csv"
INTO TABLE crm_prd_info
	FIELDS TERMINATED BY ','
	ENCLOSED BY '"'
	LINES TERMINATED BY '\n'
	IGNORE 1 LINES;


TRUNCATE TABLE crm_sales_details;
    
LOAD DATA LOCAL INFILE "C:/Users/ntani/OneDrive/Documents/10 docs/sql by Bara/sql-data-warehouse-project/datasets/source_crm/sales_details.csv"
INTO TABLE crm_sales_details
	FIELDS TERMINATED BY ','
	ENCLOSED BY '"'
	LINES TERMINATED BY '\n'
	IGNORE 1 LINES;


TRUNCATE TABLE erp_cust_az12;
    
LOAD DATA LOCAL INFILE "C:/Users/ntani/OneDrive/Documents/10 docs/sql by Bara/sql-data-warehouse-project/datasets/source_erp/cust_az12.csv"
INTO TABLE erp_cust_az12
	FIELDS TERMINATED BY ','
	ENCLOSED BY '"'
	LINES TERMINATED BY '\n'
	IGNORE 1 LINES;

	
TRUNCATE TABLE erp_loc_a101;
    
LOAD DATA LOCAL INFILE "C:/Users/ntani/OneDrive/Documents/10 docs/sql by Bara/sql-data-warehouse-project/datasets/source_erp/loc_a101.csv"
INTO TABLE erp_loc_a101
	FIELDS TERMINATED BY ','
	ENCLOSED BY '"'
	LINES TERMINATED BY '\n'
	IGNORE 1 LINES;


TRUNCATE TABLE erp_px_cat_g1v2;
    
LOAD DATA LOCAL INFILE "C:/Users/ntani/OneDrive/Documents/10 docs/sql by Bara/sql-data-warehouse-project/datasets/source_erp/px_cat_g1v2.csv"
INTO TABLE erp_px_cat_g1v2
	FIELDS TERMINATED BY ','
	ENCLOSED BY '"'
	LINES TERMINATED BY '\n'
	IGNORE 1 LINES;
