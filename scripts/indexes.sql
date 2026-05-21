CREATE INDEX IF NOT EXISTS idx_stg_customers_extracted ON staging.stg_postgres_customers (dw_extracted_at);

CREATE INDEX IF NOT EXISTS idx_fact_sales_date ON public.fact_sales_transaction (date_key);
    
