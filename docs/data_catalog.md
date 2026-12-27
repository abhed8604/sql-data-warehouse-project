# Gold Layer Data Catalog

Reference for the reporting views in the `gold` schema.

## `gold.dim_customers`

Customer dimension enriched with demographic and location details from CRM and ERP sources.

| Column | Type | Description |
| --- | --- | --- |
| `customer_key` | `INT` | Surrogate key for each customer row. |
| `customer_id` | `INT` | Source customer ID from CRM. |
| `customer_number` | `VARCHAR(50)` | Alphanumeric customer key used to join CRM and ERP records. |
| `first_name` | `VARCHAR(50)` | Customer first name. |
| `last_name` | `VARCHAR(50)` | Customer last name. |
| `country` | `VARCHAR(50)` | Customer country (standardized from ERP location data). |
| `marital_status` | `VARCHAR(50)` | `Married`, `Single`, or `n/a`. |
| `gender` | `VARCHAR(50)` | `Male`, `Female`, or `n/a` (CRM primary, ERP fallback). |
| `birthdate` | `DATE` | Date of birth (`YYYY-MM-DD`). |
| `create_date` | `DATE` | Date the customer record was created in CRM. |

## `gold.dim_products`

Current (active) product catalog joined with ERP category metadata.

| Column | Type | Description |
| --- | --- | --- |
| `product_key` | `INT` | Surrogate key for each active product row. |
| `product_id` | `INT` | Source product ID from CRM. |
| `product_number` | `VARCHAR(50)` | Product key linking sales transactions to product details. |
| `product_name` | `VARCHAR(50)` | Product name including model/size/color details. |
| `category_id` | `VARCHAR(50)` | Category code extracted from the CRM product key. |
| `category` | `VARCHAR(50)` | High-level product category (e.g., Bikes, Accessories). |
| `subcategory` | `VARCHAR(50)` | Product subcategory. |
| `maintenance` | `VARCHAR(50)` | Whether the product requires maintenance (`Yes`, `No`). |
| `cost` | `INT` | Product cost in whole currency units. |
| `product_line` | `VARCHAR(50)` | Product line (`Mountain`, `Road`, `Other Sales`, `Touring`, or `n/a`). |
| `start_date` | `DATE` | Date the product version became active. |

## `gold.fact_sales`

Order line-item fact view connected to customer and product dimensions.

| Column | Type | Description |
| --- | --- | --- |
| `order_number` | `VARCHAR(50)` | Sales order identifier (e.g., `SO54496`). |
| `product_key` | `INT` | Foreign key referencing `gold.dim_products`. |
| `customer_key` | `INT` | Foreign key referencing `gold.dim_customers`. |
| `order_date` | `DATE` | Date the order was placed. |
| `shipping_date` | `DATE` | Date the order shipped. |
| `due_date` | `DATE` | Payment due date. |
| `sales_amount` | `INT` | Line-item sales total in whole currency units. |
| `quantity` | `INT` | Units ordered. |
| `price` | `INT` | Unit price in whole currency units. |
