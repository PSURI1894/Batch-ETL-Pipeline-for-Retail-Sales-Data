import pandas as pd
import random
from datetime import datetime

def generate_inventory_csv(output_path):
    print("Generating inventory snapshots...")
    records = []
    # Generate inventory entries
    for store in [1, 2]:
        for prod in [1, 2, 3]:
            records.append({
                "log_date": datetime.today().strftime('%Y-%m-%d'),
                "store_id": store,
                "product_id": prod,
                "stock_on_hand": random.randint(10, 80),
                "reorder_point": 20,
                "supplier_lead_time_days": random.randint(2, 5)
            })
    df = pd.DataFrame(records)
    df.to_csv(output_path, index=False, encoding='utf-8')
    print(f"Inventory saved to {output_path}")

if __name__ == '__main__':
    generate_inventory_csv("inventory_snapshot.csv")
