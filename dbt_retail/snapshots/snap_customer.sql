{% snapshot snap_customer %}
{{
    config(
      target_schema='public',
      unique_key='customer_id',
      strategy='check',
      check_cols=['first_name', 'last_name', 'email', 'phone', 'address', 'city', 'state', 'zip_code'],
    )
}}
select * from {{ ref('stg_customers') }}
{% endsnapshot %}
# resolved column overlapping renames
