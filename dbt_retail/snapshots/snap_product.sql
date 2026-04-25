{% snapshot snap_product %}
{{
    config(
      target_schema='public',
      unique_key='product_id',
      strategy='check',
      check_cols=['sku', 'name', 'category', 'price', 'cost', 'stock_quantity'],
    )
}}
select * from staging.stg_postgres_products
{% endsnapshot %}
