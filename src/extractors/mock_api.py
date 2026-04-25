from fastapi import FastAPI, Query
from datetime import datetime
import pandas as pd

app = FastAPI(title="Mock Retail Online Orders REST API")

# Mock database
orders_db = [
    {
        "online_order_id": f"ON-ORD-{i:05d}",
        "customer_email": f"customer_{i%10}@online.com",
        "sku": "SKU-LAP-001" if i%2 == 0 else "SKU-KEY-003",
        "quantity": (i % 3) + 1,
        "price": 1299.99 if i%2 == 0 else 89.99,
        "order_timestamp": (datetime.now() - pd.Timedelta(hours=i)).isoformat()
    } for i in range(100)
]

@app.get("/api/v1/online-orders")
def get_orders(
    cursor: int = Query(0, description="Pagination page index cursor"),
    limit: int = Query(10, description="Items per page limit")
):
    start = cursor
    end = start + limit
    sliced = orders_db[start:end]
    next_cursor = end if end < len(orders_db) else None
    
    return {
        "data": sliced,
        "next_cursor": next_cursor,
        "total_records": len(orders_db)
    }

@app.get("/api/v1/health")
def health():
    return {"status": "healthy", "timestamp": datetime.now().isoformat()}

# Pagination and page bounds updates
    

# Rate limiting simulator configurations
    
