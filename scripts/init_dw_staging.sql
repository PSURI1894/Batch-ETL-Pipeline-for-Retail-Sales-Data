CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS dw_meta;

CREATE TABLE IF NOT EXISTS staging.stg_postgres_customers (
    customer_id INTEGER,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    phone VARCHAR(20),
    address VARCHAR(200),
    city VARCHAR(100),
    state VARCHAR(50),
    zip_code VARCHAR(20),
    oltp_created_at TIMESTAMP WITH TIME ZONE,
    oltp_updated_at TIMESTAMP WITH TIME ZONE,
    dw_extracted_at TIMESTAMP WITH TIME ZONE,
    dw_batch_id VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS staging.stg_postgres_products (
    product_id INTEGER,
    sku VARCHAR(50),
    name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10, 2),
    cost DECIMAL(10, 2),
    stock_quantity INTEGER,
    oltp_created_at TIMESTAMP WITH TIME ZONE,
    oltp_updated_at TIMESTAMP WITH TIME ZONE,
    dw_extracted_at TIMESTAMP WITH TIME ZONE,
    dw_batch_id VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS staging.stg_postgres_stores (
    store_id INTEGER,
    name VARCHAR(100),
    city VARCHAR(100),
    state VARCHAR(50),
    manager_name VARCHAR(100),
    oltp_created_at TIMESTAMP WITH TIME ZONE,
    oltp_updated_at TIMESTAMP WITH TIME ZONE,
    dw_extracted_at TIMESTAMP WITH TIME ZONE,
    dw_batch_id VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS staging.stg_postgres_orders (
    order_id INTEGER,
    customer_id INTEGER,
    store_id INTEGER,
    order_date TIMESTAMP WITH TIME ZONE,
    status VARCHAR(20),
    total_amount DECIMAL(12, 2),
    payment_method VARCHAR(30),
    oltp_created_at TIMESTAMP WITH TIME ZONE,
    oltp_updated_at TIMESTAMP WITH TIME ZONE,
    dw_extracted_at TIMESTAMP WITH TIME ZONE,
    dw_batch_id VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS staging.stg_postgres_order_items (
    order_item_id INTEGER,
    order_id INTEGER,
    product_id INTEGER,
    quantity INTEGER,
    unit_price DECIMAL(10, 2),
    discount DECIMAL(5, 2),
    oltp_created_at TIMESTAMP WITH TIME ZONE,
    oltp_updated_at TIMESTAMP WITH TIME ZONE,
    dw_extracted_at TIMESTAMP WITH TIME ZONE,
    dw_batch_id VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS staging.stg_csv_inventory (
    log_date DATE,
    store_id INTEGER,
    product_id INTEGER,
    stock_on_hand INTEGER,
    reorder_point INTEGER,
    supplier_lead_time_days INTEGER,
    dw_extracted_at TIMESTAMP WITH TIME ZONE,
    dw_batch_id VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS staging.stg_api_online_orders (
    online_order_id VARCHAR(50),
    customer_email VARCHAR(100),
    sku VARCHAR(50),
    quantity INTEGER,
    price DECIMAL(10, 2),
    order_timestamp TIMESTAMP WITH TIME ZONE,
    dw_extracted_at TIMESTAMP WITH TIME ZONE,
    dw_batch_id VARCHAR(50)
);
