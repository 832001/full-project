from flask import Flask, render_template, request, abort, jsonify, Response
from sqlalchemy import text, func
from models import (
    db, Server, DiskInfo, SystemInfo,
    NetworkInfo, InstalledApp, ProcessInfo,
    DataRun, ServerResourceSnapshot,
    ProcessResourceDetail, ServerUser,
    LastLoginInfo, ServicesInfo, VSystemChange, VDiskChange
)
from collections import Counter
import csv
import io
import os
import matplotlib.pyplot as plt
from datetime import datetime

EXPORT_DIR = "/tmp/infra_exports"
os.makedirs(EXPORT_DIR, exist_ok=True)


app = Flask(__name__)
app.config["SQLALCHEMY_DATABASE_URI"] = (
    "postgresql://postgres:Happy%40year%40123@10.20.27.115:5432/infra_inventory"
)
app.config["SQLALCHEMY_TRACK_MODIFICATIONS"] = False
db.init_app(app)


# =====================================================
# INDEX
# =====================================================
@app.route("/")
def index():
    servers = Server.query.order_by(Server.server_name).all()
    return render_template("index.html", servers=servers, q="")


# =====================================================
# SERVER DETAILS
# =====================================================
@app.route("/server/<int:server_id>")
def server_details(server_id):
    server = Server.query.get_or_404(server_id)

    # -----------------------------
    # Available runs
    # -----------------------------
    runs = (
        db.session.query(DataRun.run_id, DataRun.run_timestamp)
        .join(SystemInfo, SystemInfo.run_id == DataRun.run_id)
        .filter(SystemInfo.server_id == server_id)
        .order_by(DataRun.run_id.desc())
        .distinct()
        .all()
    )

    if not runs:
        abort(404, "No runs found for this server")

    run_from = request.args.get("run", type=int) or runs[0][0]
    tab = request.args.get("tab", "system")

    prev_run = next((r[0] for r in runs if r[0] < run_from), None)

    # -----------------------------
    # Run-based tables
    # -----------------------------
    system = SystemInfo.query.filter_by(server_id=server_id, run_id=run_from).first()
    disks = DiskInfo.query.filter_by(server_id=server_id, run_id=run_from).all()
    network = NetworkInfo.query.filter_by(server_id=server_id, run_id=run_from).all()
    apps = InstalledApp.query.filter_by(server_id=server_id, run_id=run_from).all()

    processes = (
        ProcessInfo.query
        .filter_by(server_id=server_id, run_id=run_from)
        .order_by(ProcessInfo.cpu.desc())
        .limit(50)
        .all()
    )

    users = (
        ServerUser.query
        .filter_by(server_id=server_id, run_id=run_from)
        .order_by(ServerUser.role_group, ServerUser.user_name)
        .all()
    )

    # =========================
    # USERS PER GROUP (for chart)
    # =========================
    group_counts = Counter()
    
    for u in users:
        role = u.role_group or "Unknown"
        group_counts[role] += 1
    
    group_counts = dict(group_counts)
    
    print("DEBUG group_counts:", group_counts)


    last_logins = (
        LastLoginInfo.query
        .filter_by(server_id=server_id, run_id=run_from)
        .order_by(LastLoginInfo.last_logon.desc().nullslast())
        .all()
    )

    services = (
        ServicesInfo.query
        .filter_by(server_id=server_id, run_id=run_from)
        .order_by(ServicesInfo.status.desc(), ServicesInfo.service_name)
        .all()
    )

    # -----------------------------
    # Monitoring (time-series)
    # -----------------------------
    resources = (
        ServerResourceSnapshot.query
        .filter_by(server_id=server_id)
        .order_by(ServerResourceSnapshot.snapshot_time)
        .all()
    )

    # =====================================================
    # DISK ANALYTICS
    # =====================================================
    current_disks = {
        d.device_id: {
            "used": float(d.size_gb - d.free_gb),
            "free": float(d.free_gb),
            "size": float(d.size_gb),
        }
        for d in disks
    }

    previous_disks = {}
    if prev_run:
        prev_rows = DiskInfo.query.filter_by(
            server_id=server_id, run_id=prev_run
        ).all()

        previous_disks = {
            d.device_id: {
                "used": float(d.size_gb - d.free_gb),
                "free": float(d.free_gb),
                "size": float(d.size_gb),
            }
            for d in prev_rows
        }

    # -----------------------------
    # Disk growth (used delta)
    # -----------------------------
    disk_history = {}
    for dev, cur in current_disks.items():
        prev = previous_disks.get(dev)
        disk_history[dev] = {
            "growth": round(cur["used"] - prev["used"], 2) if prev else 0
        }

    # -----------------------------
    # Disk forecasting
    # -----------------------------
    disk_forecast = {}
    if prev_run:
        run_times = dict(runs)
        days = max(
            (run_times[run_from] - run_times[prev_run]).total_seconds() / 86400,
            1,
        )

        for dev, cur in current_disks.items():
            prev = previous_disks.get(dev)
            if not prev:
                continue

            growth = cur["used"] - prev["used"]
            growth_per_day = round(growth / days, 2)

            days_left = (
                round(cur["free"] / growth_per_day, 1)
                if growth_per_day > 0
                else None
            )

            disk_forecast[dev] = {
                "growth_per_day": growth_per_day,
                "days_left": days_left,
                "alert": days_left is not None and days_left < 14,
            }

    # =====================================================
    # USER DELTA INTELLIGENCE
    # =====================================================
    def admins(run_id):
        return {
            u.user_name
            for u in ServerUser.query
            .filter_by(server_id=server_id, run_id=run_id)
            .filter(ServerUser.role_group.ilike("%admin%"))
            .all()
        }

    new_admins = set()
    removed_admins = set()

    if prev_run:
        new_admins = admins(run_from) - admins(prev_run)
        removed_admins = admins(prev_run) - admins(run_from)

    users_json = [
        {"user_name": u.user_name, "role_group": u.role_group or ""}
        for u in users
    ]

    return render_template(
        "server_details.html",
        server=server,
        runs=runs,
        run_from=run_from,
        selected_run=run_from,
        prev_run=prev_run,
        tab=tab,
        system=system,
        disks=disks,
        network=network,
        apps=apps,
        processes=processes,
        resources=resources,
        users=users,
        users_json=users_json,
        group_counts=group_counts,
        last_logins=last_logins,
        services=services,
        new_admins=new_admins,
        removed_admins=removed_admins,
        current_disks=current_disks,
        previous_disks=previous_disks,
        disk_history=disk_history,
        disk_forecast=disk_forecast,
    )


# =====================================================
# EXPORT USERS CSV
# =====================================================
@app.route("/server/<int:server_id>/users/export")
def export_server_users(server_id):
    run_id = request.args.get("run", type=int)
    if not run_id:
        abort(400, "run parameter required")

    users = (
        ServerUser.query
        .filter_by(server_id=server_id, run_id=run_id)
        .order_by(ServerUser.role_group, ServerUser.user_name)
        .all()
    )

    def generate():
        yield "user_name,role_group,computer_name,ip_address\n"
        for u in users:
            yield f"{u.user_name},{u.role_group},{u.computer_name},{u.ip_address}\n"

    return Response(
        generate(),
        mimetype="text/csv",
        headers={
            "Content-Disposition":
            f"attachment; filename=server_{server_id}_users_run_{run_id}.csv"
        },
    )


# =====================================================
# APIs
# =====================================================
@app.route("/api/server/<int:server_id>/resources")
def api_server_resources(server_id):
    rows = (
        ServerResourceSnapshot.query
        .filter_by(server_id=server_id)
        .order_by(ServerResourceSnapshot.snapshot_time)
        .all()
    )

    return {
        "labels": [r.snapshot_time.strftime("%H:%M:%S") for r in rows],
        "cpu": [float(r.cpu_total_percent or 0) for r in rows],
        "memory": [float(r.memory_total_percent or 0) for r in rows],
    }


@app.route("/api/server/<int:server_id>/top-processes")
def api_top_processes(server_id):
    snapshot_time = request.args.get("time")
    if not snapshot_time:
        return jsonify([])

    sql = text("""
        SELECT process_name, pid, cpu_percent, memory_mb,
               memory_percent, process_owner
        FROM process_resource_details
        WHERE server_id = :server_id
          AND snapshot_time::time = :snapshot_time
        ORDER BY cpu_percent DESC, memory_mb
    """)

    rows = db.session.execute(
        sql, {"server_id": server_id, "snapshot_time": snapshot_time}
    ).fetchall()

    return jsonify([
        {
            "process": r.process_name,
            "pid": r.pid,
            "cpu": float(r.cpu_percent or 0),
            "memory_mb": float(r.memory_mb or 0),
            "memory_percent": float(r.memory_percent or 0),
            "owner": r.process_owner,
        }
        for r in rows
    ])


@app.route("/api/server/<int:server_id>/disks")
def api_server_disks(server_id):
    run_id = request.args.get("run", type=int)
    if not run_id:
        abort(400)

    rows = DiskInfo.query.filter_by(server_id=server_id, run_id=run_id).all()

    return {
        d.device_id: {
            "used": float(d.size_gb - d.free_gb),
            "free": float(d.free_gb),
        }
        for d in rows
    }




# =====================================================
# EXPORT CENTER
# =====================================================
@app.route("/export", methods=["GET", "POST"])
def export_data():
    servers = Server.query.order_by(Server.server_name).all()

    if request.method == "GET":
        return render_template("export.html", servers=servers)

    server_id = request.form.get("server_id")
    datasets = request.form.getlist("datasets")
    run_mode = request.form.get("run_mode")

    if not datasets:
        abort(400, "No datasets selected")

    target_servers = servers if server_id == "all" else [
        Server.query.get_or_404(server_id)
    ]

    # =========================
    # RUN SELECTION
    # =========================
    def get_runs(server_id):
        q = (
            db.session.query(DataRun)
            .join(SystemInfo, SystemInfo.run_id == DataRun.run_id)
            .filter(SystemInfo.server_id == server_id)
        )

        if run_mode == "latest":
            return q.order_by(DataRun.run_id.desc()).limit(1).all()

        if run_mode == "run_id":
            rid = request.form.get("run_id", type=int)
            return q.filter(DataRun.run_id == rid).all()

        if run_mode == "date_range":
            d1 = request.form.get("date_from")
            d2 = request.form.get("date_to")
            return (
                q.filter(DataRun.run_timestamp.between(d1, d2))
                 .order_by(DataRun.run_id)
                 .all()
            )

        return []

    # =========================
    # CSV BUFFER
    # =========================
    csv_buffer = io.StringIO()
    writer = csv.writer(csv_buffer)

    for server in target_servers:
        runs = get_runs(server.server_id)

        for run in runs:
            run_id = run.run_id

            writer.writerow([])
            writer.writerow(["SERVER", server.server_name, "RUN", run_id])

            # =========================
            # SYSTEM
            # =========================
            if "system" in datasets:
                s = SystemInfo.query.filter_by(
                    server_id=server.server_id,
                    run_id=run_id
                ).first()

                writer.writerow(["SYSTEM"])
                writer.writerow(["OS", "CPU", "Memory_GB"])

                if s:
                    os_name = (
                        getattr(s, "os_name", None)
                        or getattr(s, "os_caption", None)
                        or getattr(s, "operating_system", None)
                        or "Unknown"
                    )

                    cpu = (
                        getattr(s, "cpu_count", None)
                        or getattr(s, "cpu_cores", None)
                        or getattr(s, "processors", None)
                        or "N/A"
                    )

                    memory = (
                        getattr(s, "total_memory_gb", None)
                        or getattr(s, "memory_gb", None)
                        or getattr(s, "total_memory", None)
                        or "N/A"
                    )

                    writer.writerow([os_name, cpu, memory])
                else:
                    writer.writerow(["No data", "", ""])

            # =========================
            # DISKS + BAR CHART
            # =========================
            if "disks" in datasets:
                disks = DiskInfo.query.filter_by(
                    server_id=server.server_id,
                    run_id=run_id
                ).all()

                writer.writerow([])
                writer.writerow(["DISKS"])
                writer.writerow(["Disk", "Size_GB", "Free_GB"])

                labels, used = [], []

                for d in disks:
                    writer.writerow([d.device_id, d.size_gb, d.free_gb])
                    labels.append(d.device_id)
                    used.append(d.size_gb - d.free_gb)

                if disks:
                    chart_path = f"{EXPORT_DIR}/{server.server_name}_run{run_id}_disks.png"

                    plt.figure(figsize=(6, 4))
                    plt.bar(labels, used)
                    plt.title(f"Disk Usage - {server.server_name}")
                    plt.ylabel("Used GB")
                    plt.tight_layout()
                    plt.savefig(chart_path)
                    plt.close()

                    writer.writerow(["DISK_CHART", chart_path])

            # =========================
            # USERS + GROUP PIE CHART
            # =========================
            if "users" in datasets:
                users = ServerUser.query.filter_by(
                    server_id=server.server_id,
                    run_id=run_id
                ).all()

                writer.writerow([])
                writer.writerow(["USERS"])
                writer.writerow(["User", "Group", "IP"])

                group_counter = Counter()

                for u in users:
                    writer.writerow([u.user_name, u.role_group, u.ip_address])
                    group_counter[u.role_group or "Unknown"] += 1

                if group_counter:
                    chart_path = f"{EXPORT_DIR}/{server.server_name}_run{run_id}_users_groups.png"

                    plt.figure(figsize=(5, 5))
                    plt.pie(
                        group_counter.values(),
                        labels=group_counter.keys(),
                        autopct="%1.1f%%",
                        startangle=140
                    )
                    plt.title(f"Users per Group - {server.server_name}")
                    plt.tight_layout()
                    plt.savefig(chart_path)
                    plt.close()

                    writer.writerow(["USERS_GROUP_CHART", chart_path])

    return Response(
        csv_buffer.getvalue(),
        mimetype="text/csv",
        headers={
            "Content-Disposition": "attachment; filename=infra_export.csv"
        }
    )

@app.route("/api/notifications/count")
def notif_count():
    last_seen = db.session.execute(
        text("SELECT last_seen_run_id FROM change_notifications LIMIT 1")
    ).scalar()

    total = db.session.execute(
        text("""
        SELECT COUNT(*) FROM (
            SELECT run_id FROM v_system_changes WHERE run_id > :last
            UNION ALL
            SELECT run_id FROM v_disk_changes WHERE run_id > :last
        ) x
        """),
        {"last": last_seen}
    ).scalar()

    return jsonify({"total": total})

from sqlalchemy import or_

from collections import defaultdict

@app.route("/changes")
def changes():
    q = request.args.get("q", "").strip()

    # Auto-clear notifications
    max_run = db.session.execute(
        text("""
            SELECT GREATEST(
                COALESCE((SELECT MAX(run_id) FROM v_system_changes), 0),
                COALESCE((SELECT MAX(run_id) FROM v_disk_changes), 0)
            )
        """)
    ).scalar()

    db.session.execute(
        text("UPDATE change_notifications SET last_seen_run_id=:r"),
        {"r": max_run}
    )
    db.session.commit()

    disk_rows = (
        db.session.query(
            VDiskChange,
            Server.server_name,
            Server.ip
        )
        .join(Server, Server.server_id == VDiskChange.server_id)
        .filter(
            or_(
                Server.ip.ilike(f"%{q}%"),
                Server.server_name.ilike(f"%{q}%")
            ) if q else True
        )
        .order_by(VDiskChange.run_id.desc())
        .all()
    )

    system_rows = (
        db.session.query(
            VSystemChange,
            Server.server_name,
            Server.ip
        )
        .join(Server, Server.server_id == VSystemChange.server_id)
        .filter(
            or_(
                Server.ip.ilike(f"%{q}%"),
                Server.server_name.ilike(f"%{q}%")
            ) if q else True
        )
        .order_by(VSystemChange.run_id.desc())
        .all()
    )

    disk_by_run = defaultdict(list)
    for row in disk_rows:
        disk_by_run[row[0].run_id].append(row)

    system_by_run = defaultdict(list)
    for row in system_rows:
        system_by_run[row[0].run_id].append(row)

    return render_template(
        "changes.html",
        disk_by_run=disk_by_run,
        system_by_run=system_by_run,
        q=q
    )



if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8088, debug=True)

