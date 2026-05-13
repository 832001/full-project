#!/usr/bin/env python3
import os
import csv
import json
import psycopg2
import sys

BASE_DIR = "/tmp/winrm_output"

conn = psycopg2.connect(
    host="10.20.27.115",
    dbname="infra_inventory",
    user="postgres",
    password="Happy@year@123"
)

# ------------------------------------------------
def create_run(cur):
    cur.execute("""
        INSERT INTO data_runs (initiated_by)
        VALUES ('ansible')
        RETURNING run_id
    """)
    return cur.fetchone()[0]

# ------------------------------------------------
def load_csv(path):
    if not os.path.exists(path):
        return []
    with open(path, newline="") as f:
        return list(csv.DictReader(f))

# ------------------------------------------------
def load_servers_from_system_info(cur, run_id):
    """
    Build hostname -> server_id mapping
    ONLY from existing servers table
    """
    server_map = {}

    rows = load_csv(f"{BASE_DIR}/system_info/system_info.csv")

    if not rows:
        print("❌ system_info.csv is empty or missing")
        sys.exit(1)

    for r in rows:
        hostname = r["ComputerName"]
        ip = r["IPAddress"]

        cur.execute("""
            SELECT server_id
            FROM servers
            WHERE ip = %s OR hostname = %s
        """, (ip, hostname))

        res = cur.fetchone()
        if not res:
            print(f"⚠ SKIP unknown server: {hostname} ({ip})")
            continue

        server_id = res[0]
        server_map[hostname] = server_id

        cur.execute("""
            INSERT INTO system_info
            (run_id, server_id, computer_name, ip_address, os,
             uptime_days, memory_gb, logical_processors)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s)
        """, (
            run_id,
            server_id,
            hostname,
            ip,
            r["OS"],
            r["UptimeDays"],
            r["MemoryGB"],
            r["LogicalProcessors"]
        ))

    if not server_map:
        print("❌ No matching servers found in DB – NOTHING imported")
        sys.exit(1)

    return server_map

# ------------------------------------------------
def import_processes(cur, run_id, server_map):
    base = f"{BASE_DIR}/cpu_memory_info"

    for hostname in os.listdir(base):
        sid = server_map.get(hostname)
        if not sid:
            print(f"⚠ SKIP processes for unknown server: {hostname}")
            continue

        pfile = f"{base}/{hostname}/processes.json"
        if not os.path.exists(pfile):
            continue

        with open(pfile) as f:
            data = json.load(f)

        for p in data:
            cur.execute("""
                INSERT INTO processes_info
                (run_id, server_id, name, pid, parent_pid,
                 cpu, working_set_mb, private_mem_mb,
                 owner, start_time, command_line)
                VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
            """, (
                run_id, sid,
                p.get("Name"),
                p.get("PID"),
                p.get("ParentPID"),
                p.get("CPU"),
                p.get("WorkingSetMB"),
                p.get("PrivateMemMB"),
                p.get("Owner"),
                p.get("StartTime"),
                p.get("CommandLine")
            ))

# ------------------------------------------------
with conn:
    with conn.cursor() as cur:
        run_id = create_run(cur)
        server_map = load_servers_from_system_info(cur, run_id)
        import_processes(cur, run_id, server_map)

print("✅ Import completed successfully")
