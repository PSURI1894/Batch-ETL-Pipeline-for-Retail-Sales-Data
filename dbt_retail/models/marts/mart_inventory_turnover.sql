-- Inventory turnover rates
select
    store_id,
    product_id,
    avg(stock_on_hand) as average_stock
from {{ ref('fact_inventory_snapshot') }}
group by 1, 2
