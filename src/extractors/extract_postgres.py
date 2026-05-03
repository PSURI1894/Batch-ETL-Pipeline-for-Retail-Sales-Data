import sys
import os
import pandas as pd
from sqlalchemy import create_engine
from s3_client import get_s3_client

def extract_table(table_name, watermark_col='updated_at'):
    engine = create_engine("postgresql://retail_admin:retail_pass@postgres-oltp:5432/retail_oltp")
    
    # Query current watermark
    dw_engine = create_engine("postgresql://dw_admin:dw_pass@postgres-dw:5432/retail_dw")
    with dw_engine.connect() as conn:
        res = conn.execute(f"SELECT last_extracted_at FROM dw_meta.extract_watermarks WHERE source_system='postgres' AND table_name='{table_name}'")
        last_watermark = res.fetchone()[0]
        
    print(f"Extracting table {table_name} with watermark: {last_watermark}")
    
    # Pull increment
    query = f"SELECT * FROM {table_name} WHERE {watermark_col} > '{last_watermark}'"
    df = pd.read_sql(query, con=engine)
    
    if df.empty:
        print(f"No new records found for {table_name}")
        return
        
    # Write as Parquet locally
    local_path = f"/tmp/{table_name}.parquet"
    df.to_parquet(local_path, compression='snappy')
    
    # Upload to MinIO
    s3 = get_s3_client()
    s3.upload_file(local_path, 'retail-bronze', f"postgres/{table_name}/{table_name}.parquet")
    print(f"Uploaded {table_name} data to Bronze data lake successfully.")

if __name__ == '__main__':
    extract_table('customers')

# Added field configuration structures and schema mapping
    
# Engine dispose configuration
