from flask import Flask, jsonify, request, render_template, session, redirect, url_for, Response, stream_with_context
from werkzeug.security import generate_password_hash, check_password_hash
import subprocess
import pymysql
import os
import io
import json
import uuid
import threading
import time
import csv

app = Flask(__name__)
app.secret_key = os.environ.get("SECRET_KEY", "change-this-in-production")

# ─────────────────────────────────────────────────────────────
#  CONFIG
# ─────────────────────────────────────────────────────────────
PLAYBOOK_CREATE_VM_VMWARE  = "/root/project/playbooks/create_vm_vmware.yml"
PLAYBOOK_CREATE_VM_HYPERV  = "/root/project/playbooks/create_vm_hyperv.yml"
# Legacy alias — kept for backward compatibility
PLAYBOOK_CREATE_VM         = PLAYBOOK_CREATE_VM_VMWARE

# In-memory job store — reset on Flask restart (fine for a provisioner tool)
vm_jobs = {}


# ─────────────────────────────────────────────────────────────
#  AUTH DECORATORS
# ─────────────────────────────────────────────────────────────
def login_required(f):
    from functools import wraps
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if "user_id" not in session:
            return redirect(url_for("login"))
        return f(*args, **kwargs)
    return decorated_function


def superadmin_required(f):
    from functools import wraps
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if session.get("role") != "superadmin":
            return "Access Denied", 403
        return f(*args, **kwargs)
    return decorated_function


# ─────────────────────────────────────────────────────────────
#  DB CONNECTION
# ─────────────────────────────────────────────────────────────
def get_db_connection():
    return pymysql.connect(
        host="10.19.8.87",
        user="root",
        password="Happy@year@123",
        database="vcenter_inventory_V2",
        cursorclass=pymysql.cursors.DictCursor
    )


# ─────────────────────────────────────────────────────────────
#  PAGE ROUTES
# ─────────────────────────────────────────────────────────────
@app.route("/")
@login_required
def home():
    return render_template("dashboard.html")

@app.route("/hosts")
@login_required
def hosts_page():
    return render_template("hosts.html")

@app.route("/clusters")
@login_required
def clusterss_page():
    return render_template("clusters.html")

@app.route("/vcenters")
@login_required
def vcenters_page():
    return render_template("vcenters.html")

@app.route("/vms")
@login_required
def vms_page():
    return render_template("vms.html")

@app.route("/datastore_vms")
@login_required
def datastore_vms_page():
    return render_template("datastore_vms.html")

@app.route("/datastores")
@login_required
def datastores_page():
    return render_template("datastores.html")

@app.route("/health")
@login_required
def health():
    return jsonify({"status": "OK"})

@app.route("/admin")
@login_required
@superadmin_required
def admin_page():
    return render_template("admin.html")

@app.route("/create_vm", methods=["GET"])
@login_required
def create_vm_page():
    return render_template("create_vm.html")


# ─────────────────────────────────────────────────────────────
#  LOGIN / LOGOUT
# ─────────────────────────────────────────────────────────────
@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        username = request.form["username"]
        password = request.form["password"]

        conn   = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("SELECT * FROM users WHERE username=%s", (username,))
        user = cursor.fetchone()
        cursor.close()
        conn.close()

        if user and check_password_hash(user["password_hash"], password):
            session["user_id"]  = user["id"]
            session["username"] = user["username"]
            session["role"]     = user["role"]
            return redirect(url_for("home"))
        else:
            return render_template("login.html", error="Invalid credentials")

    return render_template("login.html")


@app.route("/logout")
def logout():
    session.clear()
    return redirect(url_for("login"))


# ─────────────────────────────────────────────────────────────
#  USER MANAGEMENT  (superadmin only)
# ─────────────────────────────────────────────────────────────
@app.route("/api/create_user", methods=["POST"])
@login_required
@superadmin_required
def create_user():
    data     = request.json
    username = data["username"]
    password = generate_password_hash(data["password"])
    role     = data["role"]

    conn   = get_db_connection()
    cursor = conn.cursor()
    cursor.execute(
        "INSERT INTO users (username, password_hash, role) VALUES (%s, %s, %s)",
        (username, password, role)
    )
    conn.commit()
    cursor.close()
    conn.close()
    return jsonify({"status": "user created"})



# ─────────────────────────────────────────────────────────────
#  USER MANAGEMENT — LIST  (superadmin only)
# ─────────────────────────────────────────────────────────────
@app.route("/api/list_users")
@login_required
@superadmin_required
def list_users():
    conn   = get_db_connection()
    cursor = conn.cursor()
    cursor.execute(
        "SELECT id, username, role, created_at FROM users ORDER BY id DESC"
    )
    data = cursor.fetchall()
    cursor.close()
    conn.close()
    # Convert datetime to string for JSON serialisation
    for row in data:
        if "created_at" in row and row["created_at"]:
            row["created_at"] = str(row["created_at"])
    return jsonify(data)


# ─────────────────────────────────────────────────────────────
#  USER MANAGEMENT — DELETE  (superadmin only)
# ─────────────────────────────────────────────────────────────
@app.route("/api/delete_user/<int:user_id>", methods=["DELETE"])
@login_required
@superadmin_required
def delete_user(user_id):
    # Prevent self-deletion
    if user_id == session.get("user_id"):
        return jsonify({"status": "error", "message": "Cannot delete your own account"}), 400

    conn   = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("DELETE FROM users WHERE id = %s", (user_id,))
    conn.commit()
    cursor.close()
    conn.close()
    return jsonify({"status": "deleted"})


# ─────────────────────────────────────────────────────────────
#  USER MANAGEMENT — CHANGE PASSWORD  (superadmin only)
# ─────────────────────────────────────────────────────────────
@app.route("/api/change_password", methods=["POST"])
@login_required
@superadmin_required
def change_password():
    data     = request.json
    user_id  = data.get("user_id")
    new_pass = data.get("password", "").strip()

    if not new_pass or len(new_pass) < 6:
        return jsonify({"status": "error", "message": "Password must be at least 6 characters"}), 400

    conn   = get_db_connection()
    cursor = conn.cursor()
    cursor.execute(
        "UPDATE users SET password_hash = %s WHERE id = %s",
        (generate_password_hash(new_pass), user_id)
    )
    conn.commit()
    cursor.close()
    conn.close()
    return jsonify({"status": "updated"})

# ─────────────────────────────────────────────────────────────
#  DASHBOARD  API  · REST · GET /api/dashboard
# ─────────────────────────────────────────────────────────────
@app.route("/api/dashboard")
@login_required
def dashboard():
    run_id = request.args.get("run_id")

    conn   = get_db_connection()
    cursor = conn.cursor()

    if not run_id:
        cursor.execute("SELECT MAX(run_id) as max_run FROM vc_runs")
        run_id = cursor.fetchone()["max_run"]

    cursor.execute(
        "SELECT * FROM vcenter_summary_all_runs WHERE run_id = %s", (run_id,)
    )
    data = cursor.fetchall()

    cursor.execute("SELECT run_id, run_timestamp FROM vc_runs ORDER BY run_id DESC")
    runs = cursor.fetchall()

    cursor.close()
    conn.close()
    return jsonify({"run_id": run_id, "data": data, "runs": runs})


# ─────────────────────────────────────────────────────────────
#  VCENTERS  API  · REST · GET /api/vcenters
# ─────────────────────────────────────────────────────────────
@app.route("/api/vcenters")
@login_required
def vcenters():
    conn   = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT * FROM vcenters")
    data = cursor.fetchall()
    cursor.close()
    conn.close()
    return jsonify(data)


# ─────────────────────────────────────────────────────────────
#  CLUSTERS  API  · REST · GET /api/clusters
# ─────────────────────────────────────────────────────────────
@app.route("/api/clusters")
@login_required
def get_clusters():
    vcenter = request.args.get("vcenter")
    run_id  = request.args.get("run_id")

    conn   = get_db_connection()
    cursor = conn.cursor()

    if not run_id:
        cursor.execute("SELECT MAX(run_id) as max_run FROM vc_runs")
        run_id = cursor.fetchone()["max_run"]

    query  = """
        SELECT c.*, vc.vcenter_name
        FROM clusters c
        JOIN vcenters vc ON c.vcenter_id = vc.vcenter_id
        WHERE c.run_id = %s
    """
    params = [run_id]

    if vcenter:
        vc_list = vcenter.split(",")
        query  += " AND vc.vcenter_name IN (%s)" % ",".join(["%s"] * len(vc_list))
        params.extend(vc_list)

    cursor.execute(query, params)
    data = cursor.fetchall()
    cursor.close()
    conn.close()
    return jsonify(data)


@app.route("/api/cluster/<cluster_name>")
@login_required
def cluster_details(cluster_name):
    conn   = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT * FROM clusters WHERE cluster_name=%s", (cluster_name,))
    data = cursor.fetchall()
    cursor.close()
    conn.close()
    return jsonify(data)


# ─────────────────────────────────────────────────────────────
#  HOSTS  API  · REST · GET /api/hosts
# ─────────────────────────────────────────────────────────────
@app.route("/api/hosts")
@login_required
def hosts():
    vcenter = request.args.get("vcenter")
    cluster = request.args.get("cluster")
    run_id  = request.args.get("run_id")

    conn   = get_db_connection()
    cursor = conn.cursor()

    if not run_id:
        cursor.execute("SELECT MAX(run_id) as max_run FROM vc_runs")
        run_id = cursor.fetchone()["max_run"]

    query  = """
        SELECT h.*, vc.vcenter_name
        FROM hosts h
        JOIN vcenters vc ON h.vcenter_id = vc.vcenter_id
        WHERE h.run_id = %s
    """
    params = [run_id]

    if vcenter:
        vc_list = vcenter.split(",")
        query  += " AND vc.vcenter_name IN (%s)" % ",".join(["%s"] * len(vc_list))
        params.extend(vc_list)

    if cluster:
        query  += " AND h.cluster_name = %s"
        params.append(cluster)

    cursor.execute(query, params)
    data = cursor.fetchall()
    cursor.close()
    conn.close()
    return jsonify(data)


@app.route("/api/host/<host_name>")
@login_required
def host_details(host_name):
    conn   = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT * FROM hosts WHERE host_name=%s", (host_name,))
    data = cursor.fetchall()
    cursor.close()
    conn.close()
    return jsonify(data)


# ─────────────────────────────────────────────────────────────
#  VMs  API  · REST · GET /api/vms
#  Supports: pagination (?page=1&per_page=100)
#            server-side search (?q=text)
#            filters: run_id, vcenter, host, cluster
# ─────────────────────────────────────────────────────────────
@app.route("/api/vms")
@login_required
def get_vms():
    vcenter  = request.args.get("vcenter")
    host     = request.args.get("host")
    cluster  = request.args.get("cluster")
    run_id   = request.args.get("run_id")
    q        = request.args.get("q", "").strip()        # search term
    page     = max(1, int(request.args.get("page", 1)))
    per_page = min(500, int(request.args.get("per_page", 100)))

    conn   = get_db_connection()
    cursor = conn.cursor()

    if not run_id:
        cursor.execute("SELECT MAX(run_id) as max_run FROM vc_runs")
        run_id = cursor.fetchone()["max_run"]

    base = """
        FROM vm_inventory vm
        JOIN vcenters vc ON vm.vcenter_id = vc.vcenter_id
        WHERE vm.run_id = %s
    """
    params = [run_id]

    if vcenter:
        vc_list = vcenter.split(",")
        base  += " AND vc.vcenter_name IN (%s)" % ",".join(["%s"] * len(vc_list))
        params.extend(vc_list)

    if host:
        base  += " AND vm.host_name = %s"
        params.append(host)

    if cluster:
        base  += " AND vm.cluster_name = %s"
        params.append(cluster)

    if q:
        base  += """ AND (vm.vm_name   LIKE %s
                      OR vm.ip_address LIKE %s
                      OR vm.os         LIKE %s
                      OR vc.vcenter_name LIKE %s)"""
        like = f"%{q}%"
        params.extend([like, like, like, like])

    # Total count (for pagination info)
    cursor.execute("SELECT COUNT(*) AS total " + base, params)
    total = cursor.fetchone()["total"]

    # Paginated data
    offset = (page - 1) * per_page
    cursor.execute(
        "SELECT vm.vm_name, vm.cpu, vm.ram_mb, vm.os, vm.ip_address, "
        "       vm.disk_count, vm.total_disk_gb, vc.vcenter_name "
        + base + " ORDER BY vm.vm_name LIMIT %s OFFSET %s",
        params + [per_page, offset]
    )
    data = cursor.fetchall()
    cursor.close()
    conn.close()

    return jsonify({
        "data":      data,
        "total":     total,
        "page":      page,
        "per_page":  per_page,
        "pages":     (total + per_page - 1) // per_page
    })

# ─────────────────────────────────────────────────────────────
#  VMs EXPORT  · GET /api/vms/export
#  Streams a full CSV download directly from the DB — no DOM,
#  no pagination limit — works for 3000+ rows without freezing.
# ─────────────────────────────────────────────────────────────
@app.route("/api/vms/export")
@login_required
def export_vms_csv():
    import csv as csv_module
    from io import StringIO

    vcenter = request.args.get("vcenter")
    host    = request.args.get("host")
    cluster = request.args.get("cluster")
    run_id  = request.args.get("run_id")
    q       = request.args.get("q", "").strip()

    conn   = get_db_connection()
    cursor = conn.cursor()

    if not run_id:
        cursor.execute("SELECT MAX(run_id) as max_run FROM vc_runs")
        run_id = cursor.fetchone()["max_run"]

    base = """
        FROM vm_inventory vm
        JOIN vcenters vc ON vm.vcenter_id = vc.vcenter_id
        WHERE vm.run_id = %s
    """
    params = [run_id]

    if vcenter:
        vc_list = vcenter.split(",")
        base  += " AND vc.vcenter_name IN (%s)" % ",".join(["%s"] * len(vc_list))
        params.extend(vc_list)

    if host:
        base  += " AND vm.host_name = %s"
        params.append(host)

    if cluster:
        base  += " AND vm.cluster_name = %s"
        params.append(cluster)

    if q:
        base  += """ AND (vm.vm_name LIKE %s
                      OR vm.ip_address LIKE %s
                      OR vm.os LIKE %s
                      OR vc.vcenter_name LIKE %s)"""
        like = f"%{q}%"
        params.extend([like, like, like, like])

    cursor.execute(
        "SELECT vm.vm_name, vc.vcenter_name, vm.cpu, vm.ram_mb, vm.os, "
        "       vm.ip_address, vm.disk_count, vm.total_disk_gb, "
        "       vm.host_name, vm.cluster_name, vm.power_state "
        + base + " ORDER BY vm.vm_name",
        params
    )
    rows = cursor.fetchall()
    cursor.close()
    conn.close()

    # Build CSV in memory
    si = StringIO()
    # UTF-8 BOM so Excel opens it correctly
    si.write("\ufeff")
    writer = csv_module.DictWriter(si, fieldnames=[
        "vm_name", "vcenter_name", "cpu", "ram_mb", "os",
        "ip_address", "disk_count", "total_disk_gb",
        "host_name", "cluster_name", "power_state"
    ])
    writer.writeheader()
    writer.writerows(rows)

    filename = f"vms_run{run_id}_all.csv"
    return Response(
        si.getvalue(),
        mimetype="text/csv",
        headers={"Content-Disposition": f"attachment; filename={filename}"}
    )




@app.route("/api/vm/<vm_name>")
@login_required
def vm_details(vm_name):
    conn   = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT * FROM vm_inventory WHERE vm_name=%s", (vm_name,))
    vm = cursor.fetchall()
    cursor.execute("SELECT * FROM vm_disks WHERE vm_name=%s", (vm_name,))
    disks = cursor.fetchall()
    cursor.close()
    conn.close()
    return jsonify({"vm": vm, "disks": disks})


# ─────────────────────────────────────────────────────────────
#  DATASTORES  API  · REST · GET /api/datastores
# ─────────────────────────────────────────────────────────────
@app.route("/api/datastores")
@login_required
def datastores():
    vcenter = request.args.get("vcenter")
    cluster = request.args.get("cluster")
    run_id  = request.args.get("run_id")

    conn   = get_db_connection()
    cursor = conn.cursor()

    if not run_id:
        cursor.execute("SELECT MAX(run_id) as max_run FROM vc_runs")
        run_id = cursor.fetchone()["max_run"]

    query  = """
        SELECT d.*, vc.vcenter_name
        FROM datastores d
        JOIN vcenters vc ON d.vcenter_id = vc.vcenter_id
        WHERE d.run_id = %s
    """
    params = [run_id]

    if vcenter:
        vc_list = vcenter.split(",")
        query  += " AND vc.vcenter_name IN (%s)" % ",".join(["%s"] * len(vc_list))
        params.extend(vc_list)

    if cluster:
        query  += " AND d.cluster_name = %s"
        params.append(cluster)

    cursor.execute(query, params)
    data = cursor.fetchall()
    cursor.close()
    conn.close()
    return jsonify(data)


@app.route("/api/datastore_vms")
@login_required
def datastore_vms():
    datastore = request.args.get("datastore")
    run_id    = request.args.get("run_id")

    conn   = get_db_connection()
    cursor = conn.cursor()

    if not run_id:
        cursor.execute("SELECT MAX(run_id) as max_run FROM vc_runs")
        run_id = cursor.fetchone()["max_run"]

    query  = """
        SELECT DISTINCT
            vm.vm_name, vm.cpu, vm.ram_mb, vm.os,
            vm.ip_address, vm.total_disk_gb, vc.vcenter_name
        FROM vm_inventory vm
        JOIN vm_disks d  ON vm.id = d.vm_id AND d.run_id = vm.run_id
        JOIN vcenters vc ON vm.vcenter_id = vc.vcenter_id
        WHERE vm.run_id = %s
    """
    params = [run_id]

    if datastore:
        query += """
            AND TRIM(SUBSTRING_INDEX(
                SUBSTRING_INDEX(d.disk_path, ']', 1), '[', -1
            )) = %s
        """
        params.append(datastore.strip())

    cursor.execute(query, params)
    data = cursor.fetchall()
    cursor.close()
    conn.close()
    return jsonify(data)


# ─────────────────────────────────────────────────────────────
#  SEARCH  API  · REST · GET /api/search?q=
# ─────────────────────────────────────────────────────────────
@app.route("/api/search")
@login_required
def search():
    q = request.args.get("q", "")
    conn   = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("""
        SELECT vm_name, ip_address
        FROM vm_inventory
        WHERE vm_name LIKE %s OR ip_address LIKE %s
        LIMIT 50
    """, (f"%{q}%", f"%{q}%"))
    results = cursor.fetchall()
    cursor.close()
    conn.close()
    return jsonify(results)


# ─────────────────────────────────────────────────────────────
#  INVENTORY SCRIPT RUNNER  · REST · POST /api/run_script
# ─────────────────────────────────────────────────────────────
@app.route("/api/run_script", methods=["POST"])
@login_required
@superadmin_required
def run_script():
    try:
        result = subprocess.run(
            ["python3", "/root/scripts/get_inventory.py"],
            capture_output=True, text=True, timeout=300
        )
        return jsonify({
            "status":     "success",
            "stdout":     result.stdout,
            "stderr":     result.stderr,
            "returncode": result.returncode
        })
    except Exception as e:
        return jsonify({"status": "error", "error": str(e)}), 500


# ─────────────────────────────────────────────────────────────
#  VM BUILDER — INFRA DROPDOWNS  · REST · GET /api/vcenter_options
#                                          GET /api/infra_options/*
# ─────────────────────────────────────────────────────────────
def _latest_run(cursor, vcenter_id):
    """
    Return the most recent run_id that actually contains data for this vcenter_id.

    Problem: vc_runs.vcenter_id is NULL for combined multi-vCenter runs (run_id >= 6),
    so querying vc_runs directly only works for the first 5 runs (HUAWEI + HPSM only).

    Fix: Look for the vcenter_id directly in the clusters table, which always has
    vcenter_id populated regardless of the run. Fall back to hosts, then datastores.
    """
    for table in ("clusters", "hosts", "datastores", "vm_inventory"):
        try:
            cursor.execute(
                f"SELECT MAX(run_id) AS r FROM `{table}` WHERE vcenter_id = %s",
                (vcenter_id,)
            )
            row = cursor.fetchone()
            if row and row["r"] is not None:
                return row["r"]
        except Exception:
            continue
    return None


@app.route("/api/vcenter_options")
@login_required
def vcenter_options():
    conn   = get_db_connection()
    cursor = conn.cursor()
    cursor.execute(
        "SELECT vcenter_id, vcenter_name, hostname, ip_address FROM vcenters ORDER BY vcenter_name"
    )
    data = cursor.fetchall()
    cursor.close()
    conn.close()
    return jsonify(data)


@app.route("/api/infra_options/clusters")
@login_required
def infra_clusters():
    vcenter_id = request.args.get("vcenter_id")
    conn   = get_db_connection()
    cursor = conn.cursor()
    run_id = _latest_run(cursor, vcenter_id)
    if not run_id:
        cursor.close(); conn.close()
        return jsonify([])

    cursor.execute("""
        SELECT cluster_name,
               num_hosts,
               num_vms,
               ROUND(free_cpu_mhz   / 1000, 1) AS free_cpu_ghz,
               ROUND(free_memory_mb / 1024, 1) AS free_ram_gb,
               cpu_usage_percent,
               memory_usage_percent
        FROM   clusters
        WHERE  run_id = %s
          AND  vcenter_id = %s
        ORDER  BY cluster_name
    """, (run_id, vcenter_id))
    data = cursor.fetchall()
    cursor.close(); conn.close()
    return jsonify(data)


@app.route("/api/infra_options/datastores")
@login_required
def infra_datastores():
    vcenter_id = request.args.get("vcenter_id")
    conn   = get_db_connection()
    cursor = conn.cursor()
    run_id = _latest_run(cursor, vcenter_id)
    if not run_id:
        cursor.close(); conn.close()
        return jsonify([])

    cursor.execute("""
        SELECT datastore_name,
               cluster_name,
               type,
               ROUND(capacity_mb / 1024, 1) AS capacity_gb,
               ROUND(free_mb     / 1024, 1) AS free_gb,
               ROUND(used_mb     / 1024, 1) AS used_gb,
               free_percent,
               status
        FROM   datastores
        WHERE  run_id        = %s
          AND  vcenter_id    = %s
          AND  is_accessible = 1
        ORDER  BY free_mb DESC
    """, (run_id, vcenter_id))
    data = cursor.fetchall()
    cursor.close(); conn.close()
    return jsonify(data)


@app.route("/api/infra_options/hosts")
@login_required
def infra_hosts():
    vcenter_id   = request.args.get("vcenter_id")
    cluster_name = request.args.get("cluster")
    conn   = get_db_connection()
    cursor = conn.cursor()
    run_id = _latest_run(cursor, vcenter_id)
    if not run_id:
        cursor.close(); conn.close()
        return jsonify([])

    query  = """
        SELECT host_name, cluster_name, cpu_cores,
               memory_total_gb, memory_used_gb,
               ROUND(memory_total_gb - memory_used_gb, 1) AS memory_free_gb,
               power_state, connection_state
        FROM   hosts
        WHERE  run_id           = %s
          AND  vcenter_id       = %s
          AND  connection_state = 'connected'
          AND  power_state      = 'poweredOn'
    """
    params = [run_id, vcenter_id]
    if cluster_name:
        query += " AND cluster_name = %s"
        params.append(cluster_name)
    query += " ORDER BY host_name"

    cursor.execute(query, params)
    data = cursor.fetchall()
    cursor.close(); conn.close()
    return jsonify(data)


@app.route("/api/infra_options/templates")
@login_required
def infra_templates():
    vcenter_id = request.args.get("vcenter_id")
    conn   = get_db_connection()
    cursor = conn.cursor()
    run_id = _latest_run(cursor, vcenter_id)
    if not run_id:
        cursor.close(); conn.close()
        return jsonify([])

    # Strategy 1: is_template flag
    try:
        cursor.execute(
            "SELECT vm_name AS template_name, os, cpu AS default_cpu, ram_mb AS default_ram "
            "FROM vm_inventory WHERE run_id = %s AND vcenter_id = %s AND is_template = 1 ORDER BY vm_name",
            (run_id, vcenter_id)
        )
        data = cursor.fetchall()
    except Exception:
        data = []

    # Strategy 2: name pattern — pass patterns as params to avoid pymysql %% issues
    if not data:
        try:
            cursor.execute(
                "SELECT vm_name AS template_name, os, cpu AS default_cpu, ram_mb AS default_ram "
                "FROM vm_inventory WHERE run_id = %s AND vcenter_id = %s "
                "AND (LOWER(vm_name) LIKE %s OR LOWER(vm_name) LIKE %s "
                "     OR LOWER(vm_name) LIKE %s OR LOWER(vm_name) LIKE %s "
                "     OR LOWER(vm_name) LIKE %s) "
                "ORDER BY vm_name",
                (run_id, vcenter_id, '%temp%', '%tmpl%', '%golden%', '%base%', '%master%')
            )
            data = cursor.fetchall()
        except Exception:
            data = []

    # Strategy 3: all VMs as last resort
    if not data:
        try:
            cursor.execute(
                "SELECT vm_name AS template_name, os, cpu AS default_cpu, ram_mb AS default_ram "
                "FROM vm_inventory WHERE run_id = %s AND vcenter_id = %s ORDER BY vm_name LIMIT 200",
                (run_id, vcenter_id)
            )
            data = cursor.fetchall()
        except Exception:
            data = []

    cursor.close(); conn.close()
    return jsonify(data)


@app.route("/api/infra_options/networks")
@login_required
def infra_networks():
    vcenter_id = request.args.get("vcenter_id")
    conn   = get_db_connection()
    cursor = conn.cursor()
    run_id = _latest_run(cursor, vcenter_id)
    if not run_id:
        cursor.close(); conn.close()
        return jsonify([])

    # No network column in vm_inventory — return empty so UI shows manual input
    # Users type the network/VLAN name directly in the free-text field
    data = []
    cursor.close(); conn.close()
    return jsonify(data)


# ─────────────────────────────────────────────────────────────
#  VM BUILDER — PROVISION  · REST · POST /api/create_vm
#                           · SSE  · GET  /api/vm_job_status/<id>
# ─────────────────────────────────────────────────────────────
def _run_popen(cmd, log_list):
    """Run a subprocess, stream output into log_list[0], return returncode."""
    proc = subprocess.Popen(cmd, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, text=True)
    for line in iter(proc.stdout.readline, ""):
        log_list[0] += line
    proc.wait()
    return proc.returncode


def run_vm_jobs(job_id, vms):
    """
    Background thread.
    Routes each VM to the correct playbook based on hypervisor_type:
      "vmware"  → create_vm_vmware.yml  (community.vmware)
      "hyperv"  → create_vm_hyperv.yml  (community.windows / hyperv)
    Then runs the post-install script over SSH (Linux) or WinRM (Windows).
    """
    job = vm_jobs[job_id]
    job["status"] = "running"

    for idx, vm in enumerate(vms):
        job["vms"][idx]["status"] = "running"
        log = [""]   # mutable list so _run_popen can append to it

        hypervisor = vm.get("hypervisor_type", "vmware").lower().strip()
        vm_os      = vm.get("vm_os_type", "linux").lower().strip()

        job["vms"][idx]["log"] = f"[VMBuilDeR] Hypervisor: {hypervisor.upper()} | OS: {vm_os.upper()}\n\n"

        # ── Step 1: Create the VM ─────────────────────────────
        if hypervisor == "hyperv":
            playbook = PLAYBOOK_CREATE_VM_HYPERV
            # Pre-compute values with backslashes — f-strings in Python 3.9
            # cannot contain backslash characters inside the expression part
            hv_datastore = vm.get("datastore_name") or "C:\\ClusterStorage\\Volume1"
            hv_vm_folder = vm.get("vm_folder") or ""
            hv_vm_os     = vm.get("vm_os_type") or "linux"
            hv_adm_pass  = vm.get("vm_admin_password") or ""
            hv_iso_path  = vm.get("win_iso_path") or ""
            cmd = [
                "ansible-playbook", playbook,
                # Hyper-V cluster node (WinRM)
                "-e", f"hyperv_host={vm['vcenter_hostname']}",
                "-e", f"hyperv_user={vm['vcenter_username']}",
                "-e", f"hyperv_password={vm['vcenter_password']}",
                # VM identity
                "-e", f"vm_name={vm['vm_name']}",
                "-e", f"vm_hostname={vm['vm_hostname']}",
                # CSV SAN storage (Volume1–Volume5, Volume11)
                "-e", f"datastore_name={hv_datastore}",
                "-e", f"vm_folder={hv_vm_folder}",
                # Template VHDX on CSV
                "-e", f"template_name={vm['template_name']}",
                # Hyper-V virtual switch
                "-e", f"switch_name={vm['network_name']}",
                # Resources
                "-e", f"cpu={vm['cpu']}",
                "-e", f"ram_mb={vm['ram']}",
                # Guest OS (linux|windows) — controls Secure Boot in playbook
                "-e", f"vm_os_type={hv_vm_os}",
                # Guest network config
                "-e", f"vm_ip={vm['vm_ip']}",
                "-e", f"vm_netmask={vm['vm_netmask']}",
                "-e", f"vm_gateway={vm['vm_gateway']}",
                "-e", f"vm_dns={vm['vm_dns']}",
                # Guest admin creds (PowerShell Direct for network config)
                "-e", f"vm_admin_password={hv_adm_pass}",
                # Packages ISO on CSV (offline Windows app installs)
                "-e", f"win_iso_path={hv_iso_path}",
            ]
        else:
            # Default: VMware / vSphere
            playbook = PLAYBOOK_CREATE_VM_VMWARE
            cmd = [
                "ansible-playbook", playbook,
                "-e", f"vcenter_hostname={vm['vcenter_hostname']}",
                "-e", f"vcenter_username={vm['vcenter_username']}",
                "-e", f"vcenter_password={vm['vcenter_password']}",
                "-e", f"datacenter_name={vm['datacenter_name']}",
                "-e", f"cluster_name={vm['cluster_name']}",
                "-e", f"template_name={vm['template_name']}",
                "-e", f"vm_name={vm['vm_name']}",
                "-e", f"vm_hostname={vm['vm_hostname']}",
                "-e", f"vm_ip={vm['vm_ip']}",
                "-e", f"vm_netmask={vm['vm_netmask']}",
                "-e", f"vm_gateway={vm['vm_gateway']}",
                "-e", f"vm_dns={vm['vm_dns']}",
                "-e", f"datastore_name={vm['datastore_name']}",
                "-e", f"vm_folder={vm.get('vm_folder', '')}",
                "-e", f"cpu={vm['cpu']}",
                "-e", f"ram={vm['ram']}",
                "-e", f"disk_size={vm['disk_size']}",
                "-e", f"disk_type={vm['disk_type']}",
                "-e", f"network_name={vm['network_name']}",
            ]

        rc = _run_popen(cmd, log)
        job["vms"][idx]["log"] += log[0]

        if rc != 0:
            job["vms"][idx]["status"] = "failed"
            continue

        # ── Step 2: Post-install script ───────────────────────
        user_data = vm.get("user_data", "").strip()
        if not user_data:
            job["vms"][idx]["status"] = "success"
            continue

        job["vms"][idx]["log"] += "\n─── Post-Install Script ───────────────────────\n"
        log2 = [""]

        if vm_os == "windows":
            # Windows: use Ansible win_shell over WinRM
            win_user = vm.get("vm_admin_user", "Administrator")
            win_pass = vm.get("vm_admin_password", "")
            ps_cmd = [
                "ansible", vm["vm_ip"],
                "-m", "win_shell",
                "-a", user_data,
                "-e", f"ansible_user={win_user}",
                "-e", f"ansible_password={win_pass}",
                "-e", "ansible_connection=winrm",
                "-e", "ansible_winrm_transport=ntlm",
                "-e", "ansible_winrm_server_cert_validation=ignore",
            ]
        else:
            # Linux: use Ansible shell over SSH
            # user_data already contains the NFS repo mount setup if linux_repo_url is set
            ps_cmd = [
                "ansible", vm["vm_ip"],
                "-u", "root",
                "-m", "shell",
                "-a", user_data,
                "--ssh-extra-args", "-o StrictHostKeyChecking=no -o ConnectTimeout=30",
            ]

        rc2 = _run_popen(ps_cmd, log2)
        job["vms"][idx]["log"] += log2[0]

        if rc2 != 0:
            job["vms"][idx]["status"] = "failed"
            continue

        job["vms"][idx]["status"] = "success"

    job["status"] = (
        "done" if all(v["status"] == "success" for v in job["vms"])
        else "done_with_errors"
    )


@app.route("/api/create_vm", methods=["POST"])
@login_required
def api_create_vm():
    """
    REST — accepts multipart form or CSV upload.
    Spawns a background thread and returns { job_id } immediately.
    The browser then polls /api/vm_job_status/<job_id> via SSE.
    """
    vms = []

    csv_file = request.files.get("csv_file")
    if csv_file and csv_file.filename:
        stream = io.StringIO(csv_file.stream.read().decode("utf-8"))
        for row in csv.DictReader(stream):
            vms.append(row)
    else:
        fields = [
            # Hypervisor selector
            "hypervisor_type",          # "vmware" or "hyperv"
            "vm_os_type",               # "linux" or "windows"
            # Hypervisor connection (VMware: vcenter_* | Hyper-V: same fields reused)
            "vcenter_hostname", "vcenter_username", "vcenter_password",
            # VMware-specific
            "datacenter_name", "cluster_name",
            # Common
            "template_name", "vm_name", "vm_hostname", "vm_folder",
            "vm_ip", "vm_netmask", "vm_gateway", "vm_dns",
            "datastore_name", "network_name",
            "cpu", "ram", "disk_size", "disk_type",
            # Post-install
            "user_data",
            # Windows guest credentials for WinRM post-install
            "vm_admin_user", "vm_admin_password",
            # Offline repo config
            "linux_repo_url",           # e.g. http://repo.corp.local/rhel9
            "win_iso_path",             # CSV ISO e.g. C:\ClusterStorage\Volume1\ISO\packages.iso
            "win_share_path",           # SMB share (fallback, optional)
            "win_share_user",
            "win_share_password",
            # Hyper-V Windows ISO path on CSV storage
            "win_iso_path",             # e.g. C:\ClusterStorage\Volume1\ISO\packages.iso
        ]
        lists = {f: request.form.getlist(f) for f in fields}
        for i in range(len(lists["vm_name"])):
            vms.append({f: lists[f][i] if i < len(lists[f]) else "" for f in fields})

    job_id = str(uuid.uuid4())
    vm_jobs[job_id] = {
        "status":       "pending",
        "submitted_by": session.get("username"),
        "vms": [
            {"name": vm.get("vm_name", f"VM-{i+1}"), "status": "pending", "log": ""}
            for i, vm in enumerate(vms)
        ],
    }

    threading.Thread(target=run_vm_jobs, args=(job_id, vms), daemon=True).start()
    return jsonify({"job_id": job_id})


@app.route("/api/vm_job_status/<job_id>")
@login_required
def vm_job_status(job_id):
    """
    SSE — streams job JSON every 1.5 s until the job finishes.
    Protocol: text/event-stream  (NOT REST — persistent streaming connection).
    The browser uses  new EventSource('/api/vm_job_status/<id>')  to consume it.
    """
    def generate():
        while True:
            job = vm_jobs.get(job_id)
            if not job:
                yield f"data: {json.dumps({'error': 'Job not found'})}\n\n"
                break
            yield f"data: {json.dumps(job)}\n\n"
            if job["status"] in ("done", "done_with_errors"):
                break
            time.sleep(1.5)

    return Response(stream_with_context(generate()), mimetype="text/event-stream")



# ─────────────────────────────────────────────────────────────
#  DEBUG — discover actual DB columns  (superadmin only)
#  GET /api/debug/schema?table=vm_inventory
#  GET /api/debug/sample?table=vm_inventory&run_id=5&limit=3
# ─────────────────────────────────────────────────────────────
@app.route("/api/debug/schema")
@login_required
@superadmin_required
def debug_schema():
    table = request.args.get("table", "vm_inventory")
    conn   = get_db_connection()
    cursor = conn.cursor()
    try:
        cursor.execute(f"DESCRIBE `{table}`")
        cols = cursor.fetchall()
    except Exception as e:
        cursor.close(); conn.close()
        return jsonify({"error": str(e)})
    cursor.close(); conn.close()
    return jsonify({"table": table, "columns": cols})


@app.route("/api/debug/sample")
@login_required
@superadmin_required
def debug_sample():
    table  = request.args.get("table", "vm_inventory")
    run_id = request.args.get("run_id")
    limit  = int(request.args.get("limit", 3))
    conn   = get_db_connection()
    cursor = conn.cursor()
    try:
        if run_id:
            cursor.execute(f"SELECT * FROM `{table}` WHERE run_id=%s LIMIT %s",
                           (run_id, limit))
        else:
            cursor.execute(f"SELECT * FROM `{table}` LIMIT %s", (limit,))
        rows = cursor.fetchall()
    except Exception as e:
        cursor.close(); conn.close()
        return jsonify({"error": str(e)})
    cursor.close(); conn.close()
    return jsonify(rows)

# ─────────────────────────────────────────────────────────────
#  MAIN
# ─────────────────────────────────────────────────────────────
if __name__ == "__main__":
    # threaded=True is required so SSE responses don't block other requests
    app.run(host="0.0.0.0", port=5001, debug=True, threaded=True)
