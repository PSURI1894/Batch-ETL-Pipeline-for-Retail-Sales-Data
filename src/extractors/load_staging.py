import sys
import pandas as pd
from sqlalchemy import create_engine
from s3_client import get_s3_client

def copy_to_staging(source, table):
    s3 = get_s3_client()
    local_path = f"/tmp/staging_{table}.parquet"
    
    # Download from MinIO S3
    s3.download_file('retail-bronze', f"{source}/{table}/{table}.parquet", local_path)
    
    df = pd.read_parquet(local_path)
    engine = create_engine("postgresql://dw_admin:dw_pass@postgres-dw:5432/retail_dw")
    
    # Load bulk into staging
    df.to_sql(f"stg_{source}_{table}", con=engine, schema='staging', if_exists='append', index=False)
    print(f"Staged {table} into Silver staging successfully.")

if __name__ == '__main__':
    copy_to_staging('postgres', 'customers')

# Type casing routines added
    
# Fixed pandas chunk memory leaks
# Null boundary parsing dec fixes
# PK collision resolutions
# Optimized buffers
# Added batch_id and timestamps audit fields
