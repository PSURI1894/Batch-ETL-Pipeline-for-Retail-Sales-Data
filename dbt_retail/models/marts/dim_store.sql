select
    {{ surrogate_key(['store_id']) }} as store_key,
    store_id,
    name,
    city,
    state,
    manager_name,
    dw_extracted_at as updated_at
from {{ source('staging_sources', 'stg_postgres_stores') }}
