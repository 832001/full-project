#!/usr/bin/env python3
import os
import csv
import mysql.connector

input_dir = "/tmp/winrm_output"

DB_CONFIG = {
    "host": "localhost",
    "user": "root",
    "password": "mohamed111111",
    "database": "winrm"
}

conn = mysql.connector.connect(**DB_CONFIG)
cursor = conn.cursor()

def delete_old_data(table, ip_column, ip_list):
    if not ip_list:
        return
    placeholders = ','.join(['%s'] * len(ip_list))
    sql = f"DELETE FROM {table} WHERE {ip_column} IN ({placeholders})"
    cursor.execute(sql, ip_list)

# ----------------------
# Handle user_data.csv
# ----------------------
user_csv = os.path.join(input_dir, "user_data.csv")
user_ips = []

if os.path.exists(user_csv):
    with open(user_csv, newline='', encoding='utf-8') as f:
        reader = list(csv.DictReader(f))
        user_ips = list({row["PSComputerName"] for row in reader if row["PSComputerName"]})

    delete_old_data("winrm.user_data", "ps_computer_name", user_ips)

    with open(user_csv, newline='', encoding='utf-8') as f:
        reader = csv.DictReader(f)
        for row in reader:
            sql = """
                INSERT INTO winrm.user_data
                (computer_name, ip_address, local_user, admin_user, rdp_user, ps_computer_name)
                VALUES (%s, %s, %s, %s, %s, %s)
            """
            vals = (
                row.get("ComputerName", ""),
                row.get("IPAddress", ""),
                row.get("LocalUsers", ""),
                row.get("AdminUsers", ""),
                row.get("RDPUsers", ""),
                row.get("PSComputerName", "")
            )
            cursor.execute(sql, vals)

# ----------------------
# Commit and close
# ----------------------
conn.commit()
cursor.close()
conn.close()

print("✅ Old data deleted and new data inserted into MariaDB")
