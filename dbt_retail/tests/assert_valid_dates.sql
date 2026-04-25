select * from {{ ref('dim_date') }} where date_actual is null
