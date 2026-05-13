#!/usr/bin/env python3
"""
Final Ansible Inventory Importer
--------------------------------
• IP is the source of truth
• Hostname is derived from Ansible output
• Supports FQDN / short names
• Safe, idempotent inserts
"""

import os
import csv
import psycopg2
from datetime import datetime

# =========================
# CONFIG
# =========================

BASE_DIR = "/tmp/winrm_output"

DB_CONFIG = {
    "host": "10.20.27.115",
    "dbname": "infra_inventory",
    "user": "postgres",
    "password": "Happy@year@123"
}

INITIATED_BY = "ansible"

# =========================
# HELPERS
# =========================

def normalize_hostname(name: str) -> str:
    """
    tstb7-answn-01.child.root.tst → TSTB7-ANSWN-01
    """
    return name.split('.')[0].upper()


def csv_has_data(path: str) -> bool:
    try:
        with open(path, newline='', encoding='utf-8') as f:
            return len(list(csv.reader(f))) > 1
    except Exception:
        return False


# =========================
# DB CONNECTION
# =========================

conn = psycopg2.connect(**DB_CONFIG)
cur = conn.cursor()

# =========================
# CREATE RUN
# =========================

cur.execute("""
    INSERT INTO data_runs (run_timestamp, initiated_by)
    VALUES (%s, %s)
    RETURNING run_id
""", (datetime.utcnow(), INITIATED_BY))

run_id = cur.fetchone()[0]
conn.commit()

print(f"🚀 Starting import run_id={run_id}")

# =========================
# SYSTEM INFO (ROOT TABLE)
# =========================

system_csv = f"{BASE_DIR}/system_info/system_info.csv"

if not csv_has_data(system_csv):
    print("❌ system_info.csv is empty or missing")
    exit(1)

hostname_to_server = {}
ip_to_server = {}

with open(system_csv, newline='', encoding='utf-8') as f:
    reader = csv.DictReader(f)
    for row in reader:

        ip = row["IPAddress"].strip()
        computer = row["ComputerName"].strip().upper()

        # Resolve server_id using IP FIRST
        cur.execute("""
            SELECT server_id
            FROM servers
            WHERE ip = %s
        """, (ip,))
        res = cur.fetchone()

        if not res:
            print(f"⚠ SKIP system_info (unknown IP): {ip}")
            continue

        server_id = res[0]

        cur.execute("""
            INSERT INTO system_info (
                run_id, server_id, computer_name, ip_address,
                os, uptime_days, memory_gb, logical_processors
            )
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s)
        """, (
            run_id,
            server_id,
            computer,
            ip,
            row["OS"],
            int(row["UptimeDays"]),
            float(row["MemoryGB"]),
            int(row["LogicalProcessors"])
        ))

        hostname_to_server[computer] = server_id
        ip_to_server[ip] = server_id

conn.commit()
print("✅ system_info imported")

# =========================
# PROCESSES
# =========================

proc_root = f"{BASE_DIR}/cpu_memory_info"

if os.path.isdir(proc_root):
    for server_dir in os.listdir(proc_root):

        folder_path = os.path.join(proc_root, server_dir)
        csv_path = os.path.join(folder_path, "processes.csv")

        if not os.path.isfile(csv_path) or not csv_has_data(csv_path):
            continue

        short_name = normalize_hostname(server_dir)
        server_id = hostname_to_server.get(short_name)

        if not server_id:
            print(f"⚠ SKIP processes for unknown server: {server_dir}")
            continue

        with open(csv_path, newline='', encoding='utf-8') as f:
            reader = csv.DictReader(f)
            for r in reader:
                cur.execute("""
                    INSERT INTO processes_info (
                        run_id, server_id, name, pid, parent_pid,
                        cpu, working_set_mb, private_mem_mb,
                        owner, start_time, command_line
                    )
                    VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
                """, (
                    run_id, server_id,
                    r["Name"],
                    int(r["PID"]),
                    int(r["ParentPID"]) if r["ParentPID"] else None,
                    float(r["CPU"]) if r["CPU"] else 0,
                    float(r["WorkingSetMB"]) if r["WorkingSetMB"] else 0,
                    float(r["PrivateMemMB"]) if r["PrivateMemMB"] else 0,
                    r["Owner"],
                    r["StartTime"],
                    r["CommandLine"]
                ))

conn.commit()
print("✅ processes imported")

# =========================
# NETWORK INFO
# =========================

# =========================
# NETWORK INFO
# =========================

net_csv = f"{BASE_DIR}/system_info/network_info.csv"

if csv_has_data(net_csv):
    with open(net_csv, newline='', encoding='utf-8') as f:
        reader = csv.DictReader(f)

        for r in reader:
            ipv4 = r.get("IPv4", "").strip()
            computer = r.get("ComputerName", "").strip().upper()

            server_id = None

            # 1️⃣ Resolve by IP FIRST
            if ipv4:
                server_id = ip_to_server.get(ipv4)

            # 2️⃣ Fallback to hostname
            if not server_id and computer:
                server_id = hostname_to_server.get(computer)

            if not server_id:
                print(f"⚠ SKIP network for unknown server: {ipv4 or computer}")
                continue

            cur.execute("""
                INSERT INTO network_info (
                    run_id, server_id, interface_alias, description,
                    mac_address, status, link_speed, mtu,
                    dhcp_enabled, ipv4, ipv6, dns, gateway
                )
                VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
            """, (
                run_id,
                server_id,
                r.get("InterfaceAlias"),
                r.get("Description"),
                r.get("MACAddress"),
                r.get("Status"),
                r.get("LinkSpeed"),
                int(r["MTU"]) if r.get("MTU") else None,
                r.get("DHCPEnabled") == "True",
                ipv4,
                r.get("IPv6"),
                r.get("DNS"),
                r.get("Gateway")
            ))

    conn.commit()
    print("✅ network_info imported")


# =========================
# INSTALLED APPS
# =========================

apps_csv = f"{BASE_DIR}/system_info/installed_apps.csv"

if csv_has_data(apps_csv):
    with open(apps_csv, newline='', encoding='utf-8') as f:
        reader = csv.DictReader(f)
        for r in reader:
            server_id = ip_to_server.get(r["IPAddress"])
            if not server_id:
                continue

            cur.execute("""
                INSERT INTO installed_apps (
                    run_id, server_id, display_name,
                    display_version, publisher, install_date
                )
                VALUES (%s,%s,%s,%s,%s,%s)
            """, (
                run_id, server_id,
                r["DisplayName"],
                r["DisplayVersion"],
                r["Publisher"],
                r["InstallDate"] or None
            ))

    conn.commit()
    print("✅ installed_apps imported")

# =========================
# DISKS INFO
# =========================



disk_csv = f"{BASE_DIR}/system_info/disks_info.csv"

if csv_has_data(disk_csv):
    with open(disk_csv, newline='', encoding='utf-8') as f:
        reader = csv.DictReader(f)

        for r in reader:
            computer = r.get("ComputerName", "").strip().upper()
            server_id = hostname_to_server.get(computer)

            if not server_id:
                print(f"⚠ SKIP disk for unknown server: {computer}")
                continue

            cur.execute("""
                INSERT INTO disks_info (
                    run_id, server_id, device_id,
                    size_gb, free_gb, filesystem, volume_name
                )
                VALUES (%s,%s,%s,%s,%s,%s,%s)
            """, (
                run_id,
                server_id,
                r.get("DeviceID"),
                float(r["SizeGB"]) if r.get("SizeGB") else None,
                float(r["FreeGB"]) if r.get("FreeGB") else None,
                r.get("FileSystem"),
                r.get("VolumeName")
            ))

    conn.commit()
    print("✅ disks_info imported")


# =========================
# DONE
# =========================

cur.close()
conn.close()

print("🎉 Import completed successfully")

