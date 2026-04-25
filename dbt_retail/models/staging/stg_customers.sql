select
    customer_id,
    first_name,
    last_name,
    email,
    phone,
    address,
    city,
    state,
    zip_code,
    oltp_created_at as created_at,
    oltp_updated_at as updated_at,
    dw_extracted_at,
    dw_batch_id
from {{ source('staging_sources', 'stg_postgres_customers') }}
