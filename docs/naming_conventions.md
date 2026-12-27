# Naming Conventions

Standards used across schemas, tables, views, columns, and procedures in this warehouse.

## General Rules

- Use lowercase `snake_case` for all identifiers.
- Keep names in English and avoid SQL reserved keywords.

## Tables and Views

- **Bronze (`bronze`)**: `<source>_<entity>` matching source files as-is (e.g., `crm_cust_info`, `erp_loc_a101`).
- **Silver (`silver`)**: Same `<source>_<entity>` naming as Bronze for clear lineage.
- **Gold (`gold`)**: `<role>_<entity>` using:
  - `dim_` for dimensions (`dim_customers`, `dim_products`)
  - `fact_` for facts (`fact_sales`)

## Columns

- **Surrogate keys**: `<entity_singular>_key` (e.g., `customer_key`, `product_key`).
- **Warehouse metadata**: `dwh_<name>` (e.g., `dwh_create_date`).

## Procedures

- Layer loaders use `load_<layer>` (`bronze.load_bronze()`, `silver.load_silver()`).
