import sys
import os
import random
from datetime import datetime, timedelta
import psycopg2

def seed_database():
    print("Seeding Postgres OLTP Source Database...")
    conn = psycopg2.connect("postgresql://retail_admin:retail_pass@postgres-oltp:5432/retail_oltp")
    cur = conn.cursor()
    
    # Customers
    customers = [
        ('Parth', 'Shah', 'parth@dataeng.com', '123456789', '123 Spark St', 'Toronto', 'ON', 'M5V'),
        ('John', 'Doe', 'john.doe@gmail.com', '987654321', '456 Flow Rd', 'Austin', 'TX', '78701'),
        ('Sarah', 'Conner', 'sconner@cyberdyne.com', '5550199', '789 Time Ln', 'Los Angeles', 'CA', '90001')
    ]
    cur.executemany("""
        INSERT INTO customers (first_name, last_name, email, phone, address, city, state, zip_code)
        VALUES (%s, %s, %s, %s, %s, %s, %s, %s) ON CONFLICT (email) DO NOTHING;
    """, customers)
    
    # Products
    products = [
        ('SKU-LAP-001', 'Developer Laptop 16GB', 'Electronics', 1299.99, 950.00, 50),
        ('SKU-MNT-002', '4K Curved Monitor 32"', 'Electronics', 449.99, 300.00, 30),
        ('SKU-KEY-003', 'Mechanical Keyboard Red Switch', 'Accessories', 89.99, 50.00, 100)
    ]
    cur.executemany("""
        INSERT INTO products (sku, name, category, price, cost, stock_quantity)
        VALUES (%s, %s, %s, %s, %s, %s) ON CONFLICT (sku) DO NOTHING;
    """, products)
    
    # Stores
    stores = [
        ('Downtown Hub', 'Austin', 'TX', 'Alex Manager'),
        ('Uptown Outlet', 'Los Angeles', 'CA', 'Sarah Manager')
    ]
    cur.executemany("""
        INSERT INTO stores (name, city, state, manager_name)
        VALUES (%s, %s, %s, %s);
    """, stores)
    
    conn.commit()
    cur.close()
    conn.close()
    print("Database seeding completed successfully.")

if __name__ == '__main__':
    seed_database()
