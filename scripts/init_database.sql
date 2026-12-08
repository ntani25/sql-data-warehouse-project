/*
=========================================================================================
Create Schemas
=========================================================================================
Script Purpose:
  This script creates three new databases named 'dw_bronze', 'dw_silver', and 'dw_gold' after checking if each database already exists.
If the database exists, it is dropped and recreated.

NOTE:
  Since MySQL lacks a three-layer hierarchy (Instance → Database → Schema), you cannot create a single database called "DataWarehouse" and nest Bronze, Silver, and Gold schemas inside it. 
  Instead, you should create three separate MySQL databases on your server.

WARNING:
Running this script will drop the entire 'dw_bronze', 'dw_silver', and 'dw_gold' if the exist.
All data in the databases will be permanently deleted. Proceed with caution and ensure you 
have proper backups before running this script.
*/

-- Drop and recreate Schemas

DROP SCHEMA IF EXISTS dw_bronze;
CREATE SCHEMA dw_bronze;

DROP SCHEMA IF EXISTS dw_silver;
CREATE SCHEMA dw_silver;

DROP SCHEMA IF EXISTS dw_gold;
CREATE SCHEMA dw_gold;
