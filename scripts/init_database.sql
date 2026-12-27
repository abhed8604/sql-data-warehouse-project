-- Initialize the PostgreSQL data warehouse and medallion schemas.
-- In pgAdmin, run STEP 1 connected to 'postgres', then STEP 2 connected to 'datawarehouse'.

-- STEP 1: Recreate database (warning: deletes existing 'datawarehouse' data)
DROP DATABASE IF EXISTS datawarehouse WITH (FORCE);
CREATE DATABASE datawarehouse;

-- For psql CLI, uncomment:
-- \c datawarehouse

-- STEP 2: Create schemas (run connected to 'datawarehouse')
CREATE SCHEMA IF NOT EXISTS bronze;
CREATE SCHEMA IF NOT EXISTS silver;
CREATE SCHEMA IF NOT EXISTS gold;
