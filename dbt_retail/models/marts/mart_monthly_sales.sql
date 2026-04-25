select
    d.year_actual,
    d.month_name,
    sum(gross_revenue) as total_gross_revenue,
    sum(net_margin) as total_net_margin
from {{ ref('fact_sales_transaction') }} f
join {{ ref('dim_date') }} d on f.date_key = d.date_key
group by 1, 2
