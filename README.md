# PostgreSQL Data Warehouse

An end-to-end data warehouse and ETL pipeline built with PostgreSQL. It takes raw CRM and ERP CSV exports, cleans and standardizes them through a three-layer Medallion Architecture (`bronze` → `silver` → `gold`), and exposes a star schema ready for reporting and SQL analysis.

## Architecture

```mermaid
flowchart LR
    subgraph Sources["Source CSVs"]
        CRM["CRM<br/>cust_info<br/>prd_info<br/>sales_details"]
        ERP["ERP<br/>CUST_AZ12<br/>LOC_A101<br/>PX_CAT_G1V2"]
    end

    subgraph Bronze["bronze (raw tables)"]
        B["TRUNCATE + COPY"]
    end

    subgraph Silver["silver (cleaned tables)"]
        S["Dedup, normalize,<br/>fix dates & sales math"]
    end

    subgraph Gold["gold (star schema views)"]
        DC["dim_customers"]
        DP["dim_products"]
        FS["fact_sales"]
    end

    CRM --> B
    ERP --> B
    B --> S
    S --> DC
    S --> DP
    S --> FS
```

## Project Structure

```text
.
├── datasets/
│   ├── source_crm/
│   │   ├── cust_info.csv
│   │   ├── prd_info.csv
│   │   └── sales_details.csv
│   └── source_erp/
│       ├── CUST_AZ12.csv
│       ├── LOC_A101.csv
│       └── PX_CAT_G1V2.csv
├── docs/
│   ├── data_catalog.md
│   └── naming_conventions.md
├── scripts/
│   ├── init_database.sql
│   ├── bronze/
│   │   ├── ddl_bronze.sql
│   │   └── proc_load_bronze.sql
│   ├── silver/
│   │   ├── ddl_silver.sql
│   │   └── proc_load_silver.sql
│   └── gold/
│       └── ddl_gold.sql
├── tests/
│   ├── quality_checks_silver.sql
│   └── quality_checks_gold.sql
└── README.md
```

## Data Sources

| System | File | Contents |
| --- | --- | --- |
| CRM | `cust_info.csv` | Customer IDs, names, marital status, gender, create date |
| CRM | `prd_info.csv` | Product catalog, cost, product line, active dates |
| CRM | `sales_details.csv` | Order line items, dates, quantity, price, sales amount |
| ERP | `CUST_AZ12.csv` | Customer birthdates and gender |
| ERP | `LOC_A101.csv` | Customer country codes |
| ERP | `PX_CAT_G1V2.csv` | Product categories, subcategories, and maintenance flag |

## Layers

- **Bronze (`bronze`)** — Raw staging tables loaded as-is from CSVs via `bronze.load_bronze()`. Uses `TRUNCATE` followed by `COPY` (full refresh) with per-table timing logs.
- **Silver (`silver`)** — Cleaned and standardized tables loaded via `silver.load_silver()`. Handles deduplication (`ROW_NUMBER`), whitespace trimming, code normalization (gender, marital status, product line, country), key cleanup, invalid/future date handling, product end-date calculation (`LEAD`), and sales/price recalculation. Adds a `dwh_create_date` load timestamp to every table.
- **Gold (`gold`)** — Business-ready star schema implemented as views:
  - `gold.dim_customers` — CRM customers enriched with ERP birthdate and country, keyed by `customer_key`.
  - `gold.dim_products` — Active products (`prd_end_dt IS NULL`) joined with ERP category hierarchy, keyed by `product_key`.
  - `gold.fact_sales` — Sales transactions linked to both dimensions via surrogate keys.

## How to Run

### Prerequisites

- PostgreSQL (13+ recommended; tested syntax targets PostgreSQL 18)
- pgAdmin or `psql`

### Before you start

The `COPY` statements in `scripts/bronze/proc_load_bronze.sql` use absolute paths pointing to `C:/Dev/New_warehouse/datasets/...`. Update those paths if your repo lives somewhere else, and make sure the PostgreSQL service account has read access to the `datasets/` folder.

### Using pgAdmin

1. Connect to the `postgres` database and run **STEP 1** in `scripts/init_database.sql` to create `datawarehouse`.
2. Open a Query Tool connected to `datawarehouse` and run **STEP 2** to create the `bronze`, `silver`, and `gold` schemas.
3. **Bronze:** run `scripts/bronze/ddl_bronze.sql`, then `scripts/bronze/proc_load_bronze.sql`, then execute:
   ```sql
   CALL bronze.load_bronze();
   ```
4. **Silver:** run `scripts/silver/ddl_silver.sql`, then `scripts/silver/proc_load_silver.sql`, then execute:
   ```sql
   CALL silver.load_silver();
   ```
5. **Gold:** run `scripts/gold/ddl_gold.sql`.
6. **Checks:** run `tests/quality_checks_silver.sql` and `tests/quality_checks_gold.sql`.

### Using `psql`

Uncomment `\c datawarehouse` in `scripts/init_database.sql`, or run the steps directly:

```bash
psql -U postgres -c "DROP DATABASE IF EXISTS datawarehouse WITH (FORCE);" -c "CREATE DATABASE datawarehouse;"
psql -U postgres -d datawarehouse -c "CREATE SCHEMA IF NOT EXISTS bronze; CREATE SCHEMA IF NOT EXISTS silver; CREATE SCHEMA IF NOT EXISTS gold;"

psql -U postgres -d datawarehouse -f scripts/bronze/ddl_bronze.sql
psql -U postgres -d datawarehouse -f scripts/bronze/proc_load_bronze.sql
psql -U postgres -d datawarehouse -c "CALL bronze.load_bronze();"

psql -U postgres -d datawarehouse -f scripts/silver/ddl_silver.sql
psql -U postgres -d datawarehouse -f scripts/silver/proc_load_silver.sql
psql -U postgres -d datawarehouse -c "CALL silver.load_silver();"

psql -U postgres -d datawarehouse -f scripts/gold/ddl_gold.sql

psql -U postgres -d datawarehouse -f tests/quality_checks_silver.sql
psql -U postgres -d datawarehouse -f tests/quality_checks_gold.sql
```

## Data Quality Checks

- `tests/quality_checks_silver.sql` — primary key nulls/duplicates, unwanted spaces, negative or missing costs, standardized values, date ordering, and `sls_sales = sls_quantity * sls_price` consistency.
- `tests/quality_checks_gold.sql` — surrogate key uniqueness in both dimensions and referential integrity from `gold.fact_sales` to `gold.dim_customers` and `gold.dim_products`.

## Sample Queries

Revenue and volume by product category:

```sql
SELECT
    p.category,
    p.subcategory,
    COUNT(DISTINCT f.order_number) AS total_orders,
    SUM(f.quantity)                AS total_units,
    SUM(f.sales_amount)            AS total_revenue
FROM gold.fact_sales f
JOIN gold.dim_products p ON f.product_key = p.product_key
GROUP BY p.category, p.subcategory
ORDER BY total_revenue DESC;
```

Customer count and sales by country:

```sql
SELECT
    c.country,
    COUNT(DISTINCT c.customer_key) AS total_customers,
    SUM(f.sales_amount)            AS total_sales,
    ROUND(AVG(f.sales_amount), 2)  AS avg_line_value
FROM gold.fact_sales f
JOIN gold.dim_customers c ON f.customer_key = c.customer_key
GROUP BY c.country
ORDER BY total_sales DESC;
```

## Docs

- [Data Catalog](docs/data_catalog.md) — column definitions for the `gold` layer views
- [Naming Conventions](docs/naming_conventions.md) — naming standards across schemas, tables, keys, and procedures
