def test_dag_loads():
    from dags.retail_sales_master_dag import dag
    assert dag is not None
