# Retail Sales Batch ETL Pipeline
An end-to-end production-grade Batch ETL pipeline implementing the Modern Data Stack (MDS) locally using Docker Compose, PostgreSQL, Apache Airflow, dbt, MinIO, and Great Expectations.

## System Architecture
This pipeline follows the Medallion Architecture (Bronze -> Silver -> Gold):
- **Bronze (Raw Landing)**: Extraction of relational database, REST API online orders, and third-party CSV files conformed into compressed Parquet inside MinIO (S3 clone).
- **Silver (Staging)**: Copying, schema validation, and high-performance deduplication into PostgreSQL schemas.
- **Gold (Star Schema)**: Transformation into dimensional tables (SCD Type 2) and analytical marts using dbt-core.
- **Orchestration**: Apache Airflow manages sensors, rate-limit retries, and data quality check gates.
    
