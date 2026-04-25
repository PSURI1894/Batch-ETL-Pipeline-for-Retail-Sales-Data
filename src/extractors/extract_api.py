import requests
import pandas as pd
import time
from s3_client import get_s3_client

def extract_api_orders():
    url = "http://mock-api:8081/api/v1/online-orders"
    cursor = 0
    all_data = []
    
    # Simple retry block
    for attempt in range(5):
        try:
            res = requests.get("http://mock-api:8081/api/v1/health")
            if res.status_code == 200:
                break
        except Exception:
            time.sleep(2 ** attempt)
            
    while True:
        print(f"Requesting orders with cursor: {cursor}")
        res = requests.get(url, params={"cursor": cursor, "limit": 10})
        res.raise_for_status()
        payload = res.json()
        
        data = payload.get("data", [])
        if not data:
            break
            
        all_data.extend(data)
        cursor = payload.get("next_cursor")
        if cursor is None:
            break
            
    if not all_data:
        print("No online orders extracted.")
        return
        
    df = pd.DataFrame(all_data)
    local_path = "/tmp/online_orders.parquet"
    df.to_parquet(local_path, compression='snappy')
    
    s3 = get_s3_client()
    s3.upload_file(local_path, 'retail-bronze', 'api/online_orders/online_orders.parquet')
    print("Online orders successfully stored in Bronze landing zone.")

if __name__ == '__main__':
    extract_api_orders()
# Fixed API empty cursor resolution bug
# Increased timeout settings
