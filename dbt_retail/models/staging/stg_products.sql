select * from {{ source('staging_sources', 'stg_postgres_products') }}
