import os
import chardet
import pandas as pd
from s3_client import get_s3_client

def extract_inventory_csv(csv_path):
    print(f"Inspecting file encoding for: {csv_path}")
    with open(csv_path, 'rb') as f:
        raw_data = f.read(5000)
        result = chardet.detect(raw_data)
        encoding = result['encoding'] or 'utf-8'
        
    print(f"Reading file with detected encoding: {encoding}")
    df = pd.read_csv(csv_path, encoding=encoding)
    
    local_path = "/tmp/inventory_snapshot.parquet"
    df.to_parquet(local_path, compression='snappy')
    
    s3 = get_s3_client()
    s3.upload_file(local_path, 'retail-bronze', 'csv/inventory/inventory_snapshot.parquet')
    print("Bronze CSV inventory successfully ingested.")

if __name__ == '__main__':
    extract_inventory_csv("inventory_snapshot.csv")
# Quote character splits resolution fix
# Chardet decoding validation check block
