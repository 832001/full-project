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

# -----------------------
# Handle system_info.csv
# -----------------------
system_csv = os.path.join(input_dir, "system_info.csv")
system_ips = []

if os.path.exists(system_csv):
    with open(system_csv, newline='', encoding='utf-8') as f:
        reader = list(csv.DictReader(f))
        system_ips = list({row["IPAddress"] for row in reader})

    # Delete old records
    delete_old_data("winrm.system_info", "IPAddress", system_ips)

    # Reopen to re-read after deletion
    with open(system_csv, newline='', encoding='utf-8') as f:
        reader = csv.DictReader(f)
        for row in reader:
            sql = """
                INSERT INTO winrm.system_info
                (ComputerName, IPAddress, OS, UptimeDays, MemoryGB, LogicalProcessors, DiskSizeGB, FreeSpaceGB)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
            """
            vals = (
                row["ComputerName"], row["IPAddress"], row["OS"], row["UptimeDays"],
                row["MemoryGB"], row["LogicalProcessors"], row["DiskSizeGB"], row["FreeSpaceGB"]
            )
            cursor.execute(sql, vals)

# -------------------------
# Handle installed_apps.csv
# -------------------------
apps_csv = os.path.join(input_dir, "installed_apps.csv")
apps_ips = []

if os.path.exists(apps_csv):
    with open(apps_csv, newline='', encoding='utf-8') as f:
        reader = list(csv.DictReader(f))
        apps_ips = list({row["IPAddress"] for row in reader})

    # Delete old records
    delete_old_data("winrm.installed_apps", "IPAddress", apps_ips)

    # Reopen to re-read after deletion
    with open(apps_csv, newline='', encoding='utf-8') as f:
        reader = csv.DictReader(f)
        for row in reader:
            sql = """
                INSERT INTO winrm.installed_apps
                (ComputerName, IPAddress, DisplayName, DisplayVersion, Publisher, InstallDate)
                VALUES (%s, %s, %s, %s, %s, %s)
            """
            vals = (
                row["ComputerName"], row["IPAddress"],
                row["DisplayName"], row["DisplayVersion"],
                row["Publisher"], row["InstallDate"]
            )
            cursor.execute(sql, vals)

conn.commit()
cursor.close()
conn.close()

print("✅ Old data deleted and new data inserted into MariaDB")
