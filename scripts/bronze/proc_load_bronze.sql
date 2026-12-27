-- Loads raw CRM and ERP CSV files into bronze tables (full refresh).
-- Usage: CALL bronze.load_bronze();
-- Ensure the PostgreSQL service account has read access to these CSV paths.

CREATE OR REPLACE PROCEDURE bronze.load_bronze()
LANGUAGE plpgsql
AS $$
DECLARE
    v_start_time       TIMESTAMP;
    v_end_time         TIMESTAMP;
    v_batch_start_time TIMESTAMP;
    v_batch_end_time   TIMESTAMP;
BEGIN
    v_batch_start_time := clock_timestamp();
    RAISE NOTICE 'Starting bronze layer load';

    -- CRM tables
    v_start_time := clock_timestamp();
    TRUNCATE TABLE bronze.crm_cust_info;
    COPY bronze.crm_cust_info
    FROM 'C:/Dev/New_warehouse/datasets/source_crm/cust_info.csv'
    WITH (FORMAT csv, HEADER true, DELIMITER ',');
    v_end_time := clock_timestamp();
    RAISE NOTICE 'Loaded bronze.crm_cust_info in % s', ROUND(EXTRACT(EPOCH FROM (v_end_time - v_start_time))::NUMERIC, 2);

    v_start_time := clock_timestamp();
    TRUNCATE TABLE bronze.crm_prd_info;
    COPY bronze.crm_prd_info
    FROM 'C:/Dev/New_warehouse/datasets/source_crm/prd_info.csv'
    WITH (FORMAT csv, HEADER true, DELIMITER ',');
    v_end_time := clock_timestamp();
    RAISE NOTICE 'Loaded bronze.crm_prd_info in % s', ROUND(EXTRACT(EPOCH FROM (v_end_time - v_start_time))::NUMERIC, 2);

    v_start_time := clock_timestamp();
    TRUNCATE TABLE bronze.crm_sales_details;
    COPY bronze.crm_sales_details
    FROM 'C:/Dev/New_warehouse/datasets/source_crm/sales_details.csv'
    WITH (FORMAT csv, HEADER true, DELIMITER ',');
    v_end_time := clock_timestamp();
    RAISE NOTICE 'Loaded bronze.crm_sales_details in % s', ROUND(EXTRACT(EPOCH FROM (v_end_time - v_start_time))::NUMERIC, 2);

    -- ERP tables
    v_start_time := clock_timestamp();
    TRUNCATE TABLE bronze.erp_loc_a101;
    COPY bronze.erp_loc_a101
    FROM 'C:/Dev/New_warehouse/datasets/source_erp/LOC_A101.csv'
    WITH (FORMAT csv, HEADER true, DELIMITER ',');
    v_end_time := clock_timestamp();
    RAISE NOTICE 'Loaded bronze.erp_loc_a101 in % s', ROUND(EXTRACT(EPOCH FROM (v_end_time - v_start_time))::NUMERIC, 2);

    v_start_time := clock_timestamp();
    TRUNCATE TABLE bronze.erp_cust_az12;
    COPY bronze.erp_cust_az12
    FROM 'C:/Dev/New_warehouse/datasets/source_erp/CUST_AZ12.csv'
    WITH (FORMAT csv, HEADER true, DELIMITER ',');
    v_end_time := clock_timestamp();
    RAISE NOTICE 'Loaded bronze.erp_cust_az12 in % s', ROUND(EXTRACT(EPOCH FROM (v_end_time - v_start_time))::NUMERIC, 2);

    v_start_time := clock_timestamp();
    TRUNCATE TABLE bronze.erp_px_cat_g1v2;
    COPY bronze.erp_px_cat_g1v2
    FROM 'C:/Dev/New_warehouse/datasets/source_erp/PX_CAT_G1V2.csv'
    WITH (FORMAT csv, HEADER true, DELIMITER ',');
    v_end_time := clock_timestamp();
    RAISE NOTICE 'Loaded bronze.erp_px_cat_g1v2 in % s', ROUND(EXTRACT(EPOCH FROM (v_end_time - v_start_time))::NUMERIC, 2);

    v_batch_end_time := clock_timestamp();
    RAISE NOTICE 'Bronze layer load finished in % s', ROUND(EXTRACT(EPOCH FROM (v_batch_end_time - v_batch_start_time))::NUMERIC, 2);
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Bronze load failed [%] %', SQLSTATE, SQLERRM;
        RAISE;
END;
$$;
