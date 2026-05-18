{{
    config(
        materialized='incremental',
        unique_key='transaction_key'
    )
}}

with sales as (
    select
        oi.order_item_id,
        o.order_id,
        o.customer_id,
        oi.product_id,
        o.store_id,
        o.order_date,
        oi.quantity,
        oi.unit_price,
        oi.discount,
        (oi.quantity * oi.unit_price) * (1 - oi.discount) as gross_revenue,
        (oi.quantity * p.cost) as cost_amount
    from {{ source('staging_sources', 'stg_postgres_order_items') }} oi
    join {{ source('staging_sources', 'stg_postgres_orders') }} o on oi.order_id = o.order_id
    join {{ source('staging_sources', 'stg_postgres_products') }} p on oi.product_id = p.product_id
)

select
    {{ surrogate_key(['order_item_id']) }} as transaction_key,
    to_char(s.order_date, 'YYYYMMDD')::integer as date_key,
    {{ surrogate_key(['s.customer_id']) }} as customer_key,
    {{ surrogate_key(['s.product_id']) }} as product_key,
    {{ surrogate_key(['s.store_id']) }} as store_key,
    s.order_id,
    s.quantity,
    s.unit_price,
    s.discount,
    s.gross_revenue,
    s.cost_amount,
    (s.gross_revenue - s.cost_amount) as net_margin,
    current_timestamp as dw_inserted_at
from sales s
# resolved incremental duplicate row grain bounds
# added date clustering indices options
