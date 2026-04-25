with dates as (
    select generate_series(
        '2026-01-01'::date,
        '2026-12-31'::date,
        '1 day'::interval
    )::date as date_actual
)
select
    to_char(date_actual, 'YYYYMMDD')::integer as date_key,
    date_actual,
    extract(day from date_actual)::integer as day_of_month,
    to_char(date_actual, 'Day') as day_name,
    extract(month from date_actual)::integer as month_actual,
    to_char(date_actual, 'Month') as month_name,
    extract(quarter from date_actual)::integer as quarter,
    extract(year from date_actual)::integer as year_actual,
    case when extract(isodow from date_actual) in (6, 7) then true else false end as is_weekend
from dates
# leap year dates boundary additions
