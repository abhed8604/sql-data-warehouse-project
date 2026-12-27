-- Data quality checks for the silver layer.
-- Run after: CALL silver.load_silver();

-- silver.crm_cust_info: duplicate or null PKs (expect 0 rows)
SELECT cst_id, COUNT(*)
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;

-- silver.crm_cust_info: leading/trailing spaces (expect 0 rows)
SELECT cst_key
FROM silver.crm_cust_info
WHERE cst_key != TRIM(cst_key);

-- silver.crm_cust_info: allowed values check
SELECT DISTINCT cst_marital_status
FROM silver.crm_cust_info;

-- silver.crm_prd_info: duplicate or null PKs (expect 0 rows)
SELECT prd_id, COUNT(*)
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL;

-- silver.crm_prd_info: leading/trailing spaces (expect 0 rows)
SELECT prd_nm
FROM silver.crm_prd_info
WHERE prd_nm != TRIM(prd_nm);

-- silver.crm_prd_info: negative or null cost (expect 0 rows)
SELECT prd_cost
FROM silver.crm_prd_info
WHERE prd_cost < 0 OR prd_cost IS NULL;

-- silver.crm_prd_info: allowed values check
SELECT DISTINCT prd_line
FROM silver.crm_prd_info;

-- silver.crm_prd_info: invalid date ranges (expect 0 rows)
SELECT *
FROM silver.crm_prd_info
WHERE prd_end_dt < prd_start_dt;

-- bronze.crm_sales_details: malformed due dates before casting
SELECT NULLIF(sls_due_dt, 0) AS sls_due_dt
FROM bronze.crm_sales_details
WHERE sls_due_dt <= 0
    OR LENGTH(sls_due_dt::VARCHAR) != 8
    OR sls_due_dt > 20500101
    OR sls_due_dt < 19000101;

-- silver.crm_sales_details: invalid date ordering (expect 0 rows)
SELECT *
FROM silver.crm_sales_details
WHERE sls_order_dt > sls_ship_dt
   OR sls_order_dt > sls_due_dt;

-- silver.crm_sales_details: sales = quantity * price consistency (expect 0 rows)
SELECT DISTINCT sls_sales, sls_quantity, sls_price
FROM silver.crm_sales_details
WHERE sls_sales != sls_quantity * sls_price
   OR sls_sales IS NULL
   OR sls_quantity IS NULL
   OR sls_price IS NULL
   OR sls_sales <= 0
   OR sls_quantity <= 0
   OR sls_price <= 0
ORDER BY sls_sales, sls_quantity, sls_price;

-- silver.erp_cust_az12: out-of-range birthdates
SELECT DISTINCT bdate
FROM silver.erp_cust_az12
WHERE bdate < '1924-01-01'
   OR bdate > CURRENT_DATE;

-- silver.erp_cust_az12: allowed values check
SELECT DISTINCT gen
FROM silver.erp_cust_az12;

-- silver.erp_loc_a101: standardized country list
SELECT DISTINCT cntry
FROM silver.erp_loc_a101
ORDER BY cntry;

-- silver.erp_px_cat_g1v2: leading/trailing spaces (expect 0 rows)
SELECT *
FROM silver.erp_px_cat_g1v2
WHERE cat != TRIM(cat)
   OR subcat != TRIM(subcat)
   OR maintenance != TRIM(maintenance);

-- silver.erp_px_cat_g1v2: allowed values check
SELECT DISTINCT maintenance
FROM silver.erp_px_cat_g1v2;
