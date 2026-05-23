# Production-Grade Retail Sales Batch ETL Pipeline

[![CI/CD Status](https://github.com/PSURI1894/Batch-ETL-Pipeline-for-Retail-Sales-Data/actions/workflows/ci_cd.yml/badge.svg)](https://github.com/PSURI1894/Batch-ETL-Pipeline-for-Retail-Sales-Data/actions)
[![Modern Data Stack](https://img.shields.io/badge/Modern%20Data%20Stack-Local-blueviolet)](https://github.com/PSURI1894/Batch-ETL-Pipeline-for-Retail-Sales-Data)
[![Python Version](https://img.shields.io/badge/Python-3.11-blue)](https://www.python.org/)
[![dbt Core](https://img.shields.io/badge/dbt--core-1.7.4-orange)](https://www.getdbt.com/)
[![Airflow Version](https://img.shields.io/badge/Airflow-2.8.1-brightgreen)](https://airflow.apache.org/)

An end-to-end batch ETL pipeline that ingests daily retail sales transactions from multiple heterogeneous sources (operational PostgreSQL databases, a third-party REST API, and flat CSV files), cleanses and conforms the data, models it into an optimized Kimball Star Schema in an OLAP Data Warehouse, and exposes it to BI dashboards.

This project is built using a **Local Modern Data Stack** (MDS) containerized with Docker, achieving **100% AWS Free Tier parity** without incurring any cloud costs.

---

## 1. System Architecture Blueprint

The pipeline follows the classic **Medallion (Bronze → Silver → Gold) Architecture** built over a relational stack with containerized services:

```mermaid
graph TD
    subgraph "Source Systems (OLTP & APIs)"
        oltp[("PostgreSQL OLTP - Retail DB")]
        api["Mock FastAPI REST Orders API"]
        sftp["SFTP Watcher - Inventory CSVs"]
    end

    subgraph "Orchestration & Ingestion (Airflow)"
        airflow["Apache Airflow 2.8.1"]
        ext_pg["Python PG Incremental Extractor"]
        ext_api["Python API Cursor Extractor"]
        ext_csv["Python SFTP Encoding Watcher"]
    end

    subgraph "Data Lake Landing (Bronze)"
        minio[("MinIO S3-Compatible Bucket")]
    end

    subgraph "Conformation & Staging (Silver)"
        silver["PostgreSQL Warehouse - 'staging' schema"]
        dedup["Analytical Deduplication Engine"]
        quarantine["Data Quarantine Zone"]
    end

    subgraph "Transformations & Analytics (Gold)"
        dbt["dbt-core 1.7.4"]
        scd2["SCD Type 2 Snapshots"]
        star[("PostgreSQL Warehouse - 'public' schema")]
    end

    subgraph "Quality Assurance & BI"
        ge["Great Expectations Suites"]
        metabase["Metabase / Superset Dashboards"]
    end

    %% Ingestion Flow
    oltp --> ext_pg --> minio
    api --> ext_api --> minio
    sftp --> ext_csv --> minio

    %% Warehouse Processing
    minio --> silver --> dedup --> dbt
    quarantine -.->|Isolates bad schemas| silver
    
    %% Analytical Transformations
    dbt --> scd2 --> star
    star --> ge --> metabase

    %% Airflow Control
    airflow -.->|Orchestrates Tasks| ext_pg
    airflow -.->|Orchestrates Tasks| ext_api
    airflow -.->|Orchestrates Tasks| ext_csv
    airflow -.->|Orchestrates Tasks| silver
    airflow -.->|Orchestrates Transforms| dbt
    airflow -.->|Orchestrates DQ| ge
```

---

## 2. Technology Stack & Local Cloud Parity

| Cloud Service (AWS) | Local Equivalent | Role |
| :--- | :--- | :--- |
| **AWS RDS (PostgreSQL)** | `postgres-oltp` | Source Transactional DB capturing transactional writes. |
| **AWS S3** | `minio` | Bronze object storage landing zone. Compressed Parquet formats. |
| **Amazon MWAA / Airflow** | `airflow-webserver` & `airflow-scheduler` | Core workflow orchestrator managing retries, sensors, and watermarks. |
| **AWS Secrets Manager** | Environment Files / Airflow Connections | Secure credential vaulting. |
| **AWS Redshift / Snowflake** | `postgres-dw` | Analytical OLAP data warehouse. |
| **AWS Glue / dbt Cloud** | `dbt-core` | ELT transformation engine compiling conformed star schemas. |
| **AWS Athena / QuickSight** | `metabase` / `superset` | BI presentation layers. |
| **AWS CodePipeline** | GitHub Actions | Automated lint, type checking, and PyTest validation workflows. |

---

## 3. Core Database Schemas & Data Model

The final analytical warehouse (Gold layer) is modeled as a **Kimball Star Schema** to optimize query performance, join complexities, and BI reporting speeds:

```mermaid
erDiagram
    dim_date ||--o{ fact_sales_transaction : "date_key"
    dim_customer ||--o{ fact_sales_transaction : "customer_key"
    dim_product ||--o{ fact_sales_transaction : "product_key"
    dim_store ||--o{ fact_sales_transaction : "store_key"
    dim_payment_method ||--o{ fact_sales_transaction : "payment_method_key"
    
    dim_date {
        integer date_key PK
        date date_actual
        integer day_of_month
        varchar day_name
        integer month_actual
        varchar month_name
        integer quarter
        integer year_actual
        boolean is_weekend
    }
    
    dim_customer {
        integer customer_key PK
        integer customer_id "Natural Key"
        varchar first_name
        varchar last_name
        varchar email
        varchar full_address
        timestamp valid_from
        timestamp valid_to
        boolean is_current
    }

    dim_product {
        integer product_key PK
        integer product_id "Natural Key"
        varchar sku
        varchar name
        varchar category
        decimal price
        decimal cost
        timestamp valid_from
        timestamp valid_to
        boolean is_current
    }

    dim_store {
        integer store_key PK
        integer store_id "Natural Key"
        varchar name
        varchar city
        varchar state
        varchar manager_name
    }

    dim_payment_method {
        integer payment_method_key PK
        varchar payment_method
    }

    fact_sales_transaction {
        integer transaction_key PK
        integer date_key FK
        integer customer_key FK
        integer product_key FK
        integer store_key FK
        integer payment_method_key FK
        integer order_id
        integer quantity
        decimal unit_price
        decimal discount
        decimal gross_revenue
        decimal cost_amount
        decimal net_margin
        timestamp dw_inserted_at
    }
```

---

## 4. In-Depth Engineering Implementation Details

### 4.1 Watermark Incremental Engine
To prevent resource-heavy full table scans on transactional databases, ingestion is entirely driven by watermarks managed in the metadata table `dw_meta.extract_watermarks`. 
- Every task checks the high-watermark: `SELECT last_extracted_at FROM dw_meta.extract_watermarks WHERE source_system = :source AND table_name = :table;`
- Pulls only newly updated rows: `SELECT * FROM orders WHERE updated_at > :last_watermark AND updated_at <= :current_batch_timestamp;`
- On successful upload to S3 (MinIO), the watermark advances atomically. If the downstream pipeline fails, the watermark rolls back, ensuring strict **idempotency**.

### 4.2 Encoding-Resilient File Ingestion
Flat CSV drops from third-party partners can arrive with broken characters or inconsistent encodings (UTF-8, Latin-1, mixed). Our SFTP watcher utilizes Python’s `chardet` library to inspect byte headers, determine the file encoding per batch, parse it dynamically without data loss, and upload conformed Parquet logs.

### 4.3 High-Performance Silver Deduplication
Operational databases can experience double-writes or backfill repetitions. Staging loaders eliminate duplicate keys using SQL window functions before processing:
```sql
WITH ranked_rows AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY customer_id 
               ORDER BY oltp_updated_at DESC, dw_extracted_at DESC
           ) as rnk
    FROM staging.stg_postgres_customers
    WHERE dw_batch_id = :batch_id
)
SELECT * FROM ranked_rows WHERE rnk = 1;
```

### 4.4 Dimension Tracking via SCD Type 2
To preserve historical records when customers relocate or product price sheets evolve, `dim_customer` and `dim_product` utilize **dbt snapshots**. Changes in attributes automatically expire the old record and insert a new active version with adjusted `dbt_valid_from`, `dbt_valid_to`, and `is_current` boolean flags.

---

## 5. Local Setup & Quickstart Guide

### Prerequisites
- Install [Docker Desktop](https://www.docker.com/products/docker-desktop/) (and ensure the Docker Daemon is running).
- Git.

### Step 1: Clone and Boot the Services
Clone your repository and spin up the multi-container stack:
```bash
git clone https://github.com/PSURI1894/Batch-ETL-Pipeline-for-Retail-Sales-Data.git
cd Batch-ETL-Pipeline-for-Retail-Sales-Data
docker compose up --build -d
```
Verify that all 8 core containers are running and healthy:
```bash
docker compose ps
```

### Step 2: Seed the Transactional Database
Execute the database seeder to load initial customers, products, stores, and orders into the OLTP Postgres container:
```bash
docker compose exec airflow-webserver python /opt/airflow/src/extractors/db_seeder.py
```

### Step 3: Trigger the Pipeline in Airflow
1. Open your browser and navigate to the Airflow UI at `http://localhost:8080`.
2. Login with credentials: Username: `admin`, Password: `admin`.
3. Locate the `retail_sales_master_dag` and toggle it to **"On"**.
4. Click the **"Trigger DAG"** button to start the end-to-end data pipeline!

### Step 4: Access Your Data Lake & Warehouse
- **MinIO (S3 Landing Zone)**: Open `http://localhost:9001` (Username: `minio_admin`, Password: `minio_pass`) to view the compressed Parquet landing files inside the `retail-bronze` bucket.
- **Postgres DW (OLAP Warehouse)**: Connect using any SQL client (like DBeaver or pgAdmin):
  - **Host**: `localhost`
  - **Port**: `5433` *(mapped from 5432 to avoid conflicts)*
  - **Database**: `retail_dw`
  - **User**: `dw_admin`
  - **Password**: `dw_pass`
  - **Staging Schema**: `staging` (Silver conformed views)
  - **Analytics Schema**: `public` (Gold star conformed tables)

---

## 6. Pipeline Validation & CI/CD Testing

The project is backed by a fully automated Python unit test suite utilizing **pytest**.
The testing framework:
1. Validates the structural schema of the Airflow master DAG.
2. Asserts paginated REST API cursor boundaries.
3. Tests Latin-1 and UTF-8 CSV watchers.
4. Validates staging COPY loaders and window deduplication scripts.

### CI/CD Workflow
Every code change or push to the `main` branch triggers the **GitHub Actions Pipeline** defined in `.github/workflows/ci_cd.yml`. It sets up Python 3.11, builds the dependencies from `requirements.txt` (handling Airflow and SQLAlchemy compatibility), runs lints, and triggers:
```bash
python -m pytest tests/
```
All path and import resolutions are handled globally via `pytest.ini` configs.
