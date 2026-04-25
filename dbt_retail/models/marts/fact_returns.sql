-- Simple return transactional facts table
select
    order_id,
    total_amount as refund_amount
from {{ source('staging_sources', 'stg_postgres_orders') }}
