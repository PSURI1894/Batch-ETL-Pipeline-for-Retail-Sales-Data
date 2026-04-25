-- Accumulating Snapshot for orders lifecycle
select
    order_id,
    customer_id,
    store_id,
    order_date,
    status,
    total_amount
from {{ source('staging_sources', 'stg_postgres_orders') }}
