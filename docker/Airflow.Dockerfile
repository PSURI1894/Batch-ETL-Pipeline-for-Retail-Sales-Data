FROM apache/airflow:2.8.1-python3.11

USER root
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libpq-dev \
    git \
    curl \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

USER airflow
RUN pip install --no-cache-dir \
    pandas \
    pyarrow \
    sqlalchemy \
    psycopg2-binary \
    requests \
    chardet \
    dbt-core==1.7.4 \
    dbt-postgres==1.7.4 \
    great-expectations==0.18.8
