-- Daily stock periodic snapshot
select
    log_date,
    store_id,
    product_id,
    stock_on_hand,
    reorder_point
from {{ source('staging_sources', 'stg_csv_inventory') }}
