-- Kimball Star Schema (Gold Layer placeholders)
CREATE TABLE IF NOT EXISTS dim_date (
    date_key INTEGER PRIMARY KEY,
    date_actual DATE UNIQUE NOT NULL,
    day_of_month INTEGER NOT NULL,
    day_name VARCHAR(10) NOT NULL,
    month_actual INTEGER NOT NULL,
    month_name VARCHAR(10) NOT NULL,
    quarter INTEGER NOT NULL,
    year_actual INTEGER NOT NULL,
    is_weekend BOOLEAN NOT NULL
);

CREATE TABLE IF NOT EXISTS dw_meta.extract_watermarks (
    source_system VARCHAR(50) NOT NULL,
    table_name VARCHAR(50) NOT NULL,
    last_extracted_at TIMESTAMP WITH TIME ZONE NOT NULL,
    last_run_id VARCHAR(100),
    PRIMARY KEY (source_system, table_name)
);

-- Seed metadata
INSERT INTO dw_meta.extract_watermarks (source_system, table_name, last_extracted_at)
VALUES 
('postgres', 'customers', '1970-01-01 00:00:00+00'),
('postgres', 'products', '1970-01-01 00:00:00+00'),
('postgres', 'stores', '1970-01-01 00:00:00+00'),
('postgres', 'orders', '1970-01-01 00:00:00+00'),
('postgres', 'order_items', '1970-01-01 00:00:00+00'),
('api', 'online_orders', '1970-01-01 00:00:00+00')
ON CONFLICT DO NOTHING;

-- High watermark storage procedures
    
