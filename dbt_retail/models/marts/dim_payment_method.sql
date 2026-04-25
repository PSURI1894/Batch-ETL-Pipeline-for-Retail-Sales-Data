select distinct
    payment_method,
    {{ surrogate_key(['payment_method']) }} as payment_method_key
from {{ source('staging_sources', 'stg_postgres_orders') }}
