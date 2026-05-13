# app.py
import re
import csv
import subprocess
import os
import json
from flask import Flask, render_template, request, redirect, url_for, send_file, flash, session
import psycopg2
from psycopg2 import sql, extras
from functools import wraps
from werkzeug.utils import secure_filename

app = Flask(__name__)
#app.secret_key = 'your_secret_key_here'  # CHANGE THIS IN PRODUCTION
import secrets
app.secret_key = secrets.token_hex(32)

INVENTORY_FILE = 'inventory.ini'
PLAYBOOKS_DIR = '/root/project/playbooks'
ADD_USER_PLAYBOOK = 'add-users.yml'
PLAYBOOK_PATH = '/root/project/playbooks/create_vm.yml'

# PostgreSQL Database Configuration
DB_CONFIG = {
    'host': '10.20.27.115',
  #  'port': '5432',  # Default PostgreSQL port
    'user': 'postgres',  # Change this
    'password': 'Happy@year@123',  # Change this
    'database': 'winrm'
}

def get_db_connection():
    """Create and return a PostgreSQL database connection"""
    try:
        conn = psycopg2.connect(**DB_CONFIG)
        return conn
    except psycopg2.Error as e:
        print(f"Database connection error: {e}")
        raise

def init_db():
    """Initialize database tables if they don't exist"""
    conn = None
    cursor = None
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        
        # Create user_data table
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS user_data (
                id SERIAL PRIMARY KEY,
                ip_address VARCHAR(15) NOT NULL,
                computer_name VARCHAR(255) NOT NULL,
                local_user VARCHAR(255),
                admin_user VARCHAR(255),
                rdp_user VARCHAR(255),
                ps_computer_name VARCHAR(255)
            )
        """)
        
        # Create system_info table
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS system_info (
                id SERIAL PRIMARY KEY,
                IPAddress VARCHAR(15),
                ComputerName VARCHAR(255),
                OperatingSystem VARCHAR(255),
                Version VARCHAR(100),
                Manufacturer VARCHAR(255),
                Model VARCHAR(255),
                TotalMemory VARCHAR(50),
                Processor VARCHAR(255),
                LastUpdated TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        # Create installed_apps table
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS installed_apps (
                id SERIAL PRIMARY KEY,
                IPAddress VARCHAR(15),
                ComputerName VARCHAR(255),
                DisplayName VARCHAR(255),
                DisplayVersion VARCHAR(100),
                Publisher VARCHAR(255),
                InstallDate DATE,
                LastUpdated TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        conn.commit()
        print("Database tables initialized successfully")
        
    except psycopg2.Error as e:
        print(f"Database initialization error: {e}")
        if conn:
            conn.rollback()
        raise
    finally:
        if cursor:
            cursor.close()
        if conn:
            conn.close()

def login_required(f):
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if not session.get('logged_in'):
            flash('You need to log in first.', 'warning')
            return redirect(url_for('login'))
        return f(*args, **kwargs)
    return decorated_function

@app.route('/login', methods=['GET', 'POST'])
def login():
    if request.method == 'POST':
        username = request.form.get('username')
        password = request.form.get('password')
        if username == 'admin' and password == 'admin123':  # CHANGE THIS
            session['logged_in'] = True
            flash('Logged in successfully.', 'success')
            return redirect(url_for('index'))
        else:
            flash('Invalid credentials.', 'danger')
    return render_template('login.html')

@app.route('/logout')
def logout():
    session.clear()
    flash('Logged out.', 'info')
    return redirect(url_for('login'))

def read_ips():
    ips = []
    inside_windows = False
    try:
        with open(INVENTORY_FILE, 'r') as f:
            for line in f:
                line_strip = line.strip()
                if line_strip == '[windows]':
                    inside_windows = True
                    continue
                if line_strip.startswith('[') and inside_windows:
                    break
                if inside_windows and re.match(r'^\d+\.\d+\.\d+\.\d+$', line_strip):
                    ips.append(line_strip)
    except FileNotFoundError:
        pass
    return ips

def add_ip(ip):
    if not re.match(r'^\d+\.\d+\.\d+\.\d+$', ip):
        return False

    try:
        with open(INVENTORY_FILE, 'r') as f:
            lines = f.readlines()
    except FileNotFoundError:
        lines = ['[windows]\n']

    if any(ip == line.strip() for line in lines):
        return False

    try:
        index = lines.index('[windows]\n') + 1
    except ValueError:
        lines.append('[windows]\n')
        index = len(lines)

    lines.insert(index, ip + '\n')

    with open(INVENTORY_FILE, 'w') as f:
        f.writelines(lines)
    return True

def insert_user_data(ip, computer_name, local_user, admin_user, rdp_user, ps_computer_name):
    conn = None
    cursor = None
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("""
            INSERT INTO user_data (
                ip_address, computer_name, local_user,
                admin_user, rdp_user, ps_computer_name
            ) VALUES (%s, %s, %s, %s, %s, %s)
        """, (ip, computer_name, local_user, admin_user, rdp_user, ps_computer_name))
        conn.commit()
        return True
    except psycopg2.Error as err:
        print(f"DB Error during insert: {err}")
        if conn:
            conn.rollback()
        return False
    finally:
        if cursor:
            cursor.close()
        if conn:
            conn.close()

def fetch_user_data(search_ip=None):
    conn = None
    cursor = None
    try:
        conn = get_db_connection()
        # Use RealDictCursor for dictionary-like row access
        cursor = conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor)
        if search_ip:
            cursor.execute("""
                SELECT id, ip_address, computer_name, local_user, admin_user, rdp_user, ps_computer_name
                FROM user_data
                WHERE ps_computer_name ILIKE %s
            """, ('%' + search_ip + '%',))
        else:
            cursor.execute("""
                SELECT id, ip_address, computer_name, local_user, admin_user, rdp_user, ps_computer_name
                FROM user_data
            """)
        return cursor.fetchall()
    except psycopg2.Error as err:
        print(f"DB Error during fetch: {err}")
        return []
    finally:
        if cursor:
            cursor.close()
        if conn:
            conn.close()

def delete_user_by_id(user_id):
    conn = None
    cursor = None
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("DELETE FROM user_data WHERE id = %s", (user_id,))
        conn.commit()
    except psycopg2.Error as err:
        print(f"DB Error during delete: {err}")
        if conn:
            conn.rollback()
    finally:
        if cursor:
            cursor.close()
        if conn:
            conn.close()

def get_playbooks():
    try:
        return sorted([f for f in os.listdir(PLAYBOOKS_DIR) if f.endswith(('.yml', '.yaml'))])
    except FileNotFoundError:
        return []

@app.route('/')
@login_required
def index():
    return render_template('index.html')

@app.route('/list')
@login_required
def list_ips():
    return render_template('list.html', ips=read_ips())

@app.route('/add', methods=['GET', 'POST'])
@login_required
def add():
    if request.method == 'POST':
        if 'file' in request.files:
            file = request.files['file']
            if file and file.filename.endswith('.csv'):
                stream = file.stream.read().decode("utf-8").splitlines()
                reader = csv.reader(stream)
                added = 0
                for row in reader:
                    for ip in row:
                        if add_ip(ip.strip()):
                            added += 1
                flash(f'{added} IP(s) added from CSV.', 'success')
            else:
                flash('Upload a valid CSV file.', 'warning')
        elif 'ip' in request.form:
            ip = request.form['ip'].strip()
            if add_ip(ip):
                flash('IP added successfully.', 'success')
            else:
                flash('Invalid IP or already exists.', 'warning')
    return render_template('add.html')

@app.route('/delete/<ip>', methods=['POST'])
@login_required
def delete_ip(ip):
    try:
        with open(INVENTORY_FILE, 'r') as f:
            lines = f.readlines()
        new_lines, inside = [], False
        for line in lines:
            if line.strip() == '[windows]':
                inside = True
                new_lines.append(line)
                continue
            elif line.strip().startswith('[') and line.strip() != '[windows]':
                inside = False
            if inside and line.strip() == ip:
                continue
            new_lines.append(line)
        with open(INVENTORY_FILE, 'w') as f:
            f.writelines(new_lines)
        flash(f'IP {ip} deleted.', 'success')
    except FileNotFoundError:
        flash('Inventory file missing.', 'danger')
    return redirect(url_for('list_ips'))

@app.route('/export')
@login_required
def export():
    with open('exported_ips.csv', 'w', newline='') as f:
        writer = csv.writer(f)
        for ip in read_ips():
            writer.writerow([ip])
    return send_file('exported_ips.csv', as_attachment=True)

@app.route('/run_script', methods=['GET', 'POST'])
@login_required
def run_script():
    result = None
    ips = read_ips()
    playbooks = get_playbooks()

    if request.method == 'POST':
        playbook = request.form.get('playbook')
        runner_username = request.form.get('runner_username')
        runner_password = request.form.get('runner_password')

        if not playbook:
            flash("No playbook selected.", 'warning')
            return render_template('run_script.html', result=result, ips=ips, playbooks=playbooks)

        ip_limit = ','.join(request.form.getlist('ips')) if 'run_all' not in request.form else ','.join(ips)
        if not ip_limit:
            flash("No IPs selected.", 'warning')
            return render_template('run_script.html', result=result, ips=ips, playbooks=playbooks)

        if not runner_username or not runner_password:
            flash("Runner username and password are required.", 'warning')
            return render_template('run_script.html', result=result, ips=ips, playbooks=playbooks)

        try:
            completed = subprocess.run(
                [
                    'ansible-playbook',
                    os.path.join(PLAYBOOKS_DIR, playbook),
                    '-i', INVENTORY_FILE,
                    '--extra-vars',
                    f"ansible_user={runner_username} ansible_password={runner_password}"
                ],
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True
            )
            result = completed.stdout + '\n' + completed.stderr
        except Exception as e:
            result = f"Ansible error: {e}"

    return render_template('run_script.html', result=result, ips=ips, playbooks=playbooks)

UPLOAD_FOLDER = 'uploads'
ALLOWED_EXTENSIONS = {'csv'}

app.config['UPLOAD_FOLDER'] = UPLOAD_FOLDER

def allowed_file(filename):
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS

UPLOAD_FOLDER = os.path.join(os.getcwd(), 'uploads')

@app.route('/add_users', methods=['GET', 'POST'])
def add_user():
    if request.method == 'POST':
        runner_username = request.form.get('runner_username')
        runner_password = request.form.get('runner_password')

        if not runner_username or not runner_password:
            flash("All fields are required!")
            return render_template('add_users.html')

        csv_file = request.files.get('csv_file')
        if csv_file and csv_file.filename:
            os.makedirs(UPLOAD_FOLDER, exist_ok=True)
            file_path = os.path.join(UPLOAD_FOLDER, 'users.csv')
            csv_file.save(file_path)

            extra_vars = f"ansible_user={runner_username} ansible_password={runner_password} users_file={file_path}"
        else:
            flash("CSV file is required!")
            return render_template('add_users.html')

        completed = subprocess.run(
            [
                'ansible-playbook',
                os.path.join(PLAYBOOKS_DIR, ADD_USER_PLAYBOOK),
                '-i', INVENTORY_FILE,
                '--extra-vars', extra_vars
            ],
            capture_output=True,
            text=True
        )

        return render_template('add_users.html', result=completed.stdout + completed.stderr)

    return render_template('add_users.html')

@app.route('/windows_updates', methods=['GET', 'POST'])
@login_required
def windows_updates():
    result = None
    ips = read_ips()
    playbook = '/root/project/playbooks/install-updates.yml'

    if request.method == 'POST':
        install_mode = request.form.get('install_mode')
        reboot_mode = request.form.get('reboot_mode')
        install_time = request.form.get('install_time')
        reboot_time = request.form.get('reboot_time')
        install_range = request.form.get('install_range')
        reboot_range = request.form.get('reboot_range')
        runner_username = request.form.get('runner_username')
        runner_password = request.form.get('runner_password')

        selected_ips = request.form.getlist('ips')
        ip_limit = ','.join(selected_ips) if 'run_all' not in request.form else ','.join(ips)

        if not install_mode or not reboot_mode:
            flash("Install mode and reboot mode are required.", 'warning')
            return render_template('windows_updates.html', result=result, ips=ips)

        if not runner_username or not runner_password:
            flash("Runner username and password are required.", 'warning')
            return render_template('windows_updates.html', result=result, ips=ips)

        if not ip_limit:
            flash("No target IPs selected.", 'warning')
            return render_template('windows_updates.html', result=result, ips=ips)

        # Build extra-vars dictionary
        extra_vars = {
            "ansible_user": runner_username,
            "ansible_password": runner_password,
            "install_mode": install_mode,
            "reboot_mode": reboot_mode
        }

        if install_mode == "Specific" and install_time:
            extra_vars["install_time"] = install_time
        if install_mode == "Random" and install_range:
            extra_vars["install_range"] = install_range

        if reboot_mode == "Specific" and reboot_time:
            extra_vars["reboot_time"] = reboot_time
        if reboot_mode == "Random" and reboot_range:
            extra_vars["reboot_range"] = reboot_range

        try:
            completed = subprocess.run(
                [
                    'ansible-playbook',
                    playbook,
                    '-i', INVENTORY_FILE,
                    '--limit', ip_limit,
                    '--extra-vars', json.dumps(extra_vars)
                ],
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True
            )
            result = completed.stdout + '\n' + completed.stderr
        except Exception as e:
            result = f"Ansible error: {e}"

    return render_template('windows_updates.html', result=result, ips=ips)

@app.route('/users', methods=['GET', 'POST'])
@login_required
def users():
    if request.method == 'POST' and request.form.get('action') == 'delete':
        delete_user_by_id(request.form['id'])
        flash('User deleted.', 'success')
        return redirect(url_for('users'))

    search_ip = request.args.get('search')
    return render_template('users.html', users=fetch_user_data(search_ip), search_ip=search_ip or '')

@app.route('/users/add', methods=['GET', 'POST'])
@login_required
def add_user_record():
    if request.method == 'POST':
        data = {
            'ip': request.form.get('ip', '').strip(),
            'computer_name': request.form.get('computer_name', '').strip(),
            'local_user': request.form.get('local_user', '').strip(),
            'admin_user': request.form.get('admin_user', '').strip(),
            'rdp_user': request.form.get('rdp_user', '').strip(),
            'ps_computer_name': request.form.get('ps_computer_name', '').strip()
        }

        if not data['ip'] or not data['computer_name']:
            flash('IP and Computer Name are required.', 'danger')
        elif insert_user_data(**data):
            flash('User added.', 'success')
            return redirect(url_for('users'))
        else:
            flash('Failed to add user.', 'danger')

    return render_template('add_user.html')

@app.route('/system')
@login_required
def system():
    search = request.args.get('search', '')
    conn = None
    cursor = None
    try:
        conn = get_db_connection()
        cursor = conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor)
        if search:
            query = "SELECT * FROM system_info WHERE IPAddress ILIKE %s OR ComputerName ILIKE %s"
            cursor.execute(query, (f"%{search}%", f"%{search}%"))
        else:
            query = "SELECT * FROM system_info"
            cursor.execute(query)
        return render_template('system.html', data=cursor.fetchall(), search=search)
    except Exception as e:
        print(f"Error in /system: {e}")
        return f"Error: {e}", 500
    finally:
        if cursor:
            cursor.close()
        if conn:
            conn.close()

@app.route('/apps')
@login_required
def apps():
    search = request.args.get('search', '')
    conn = None
    cursor = None
    try:
        conn = get_db_connection()
        cursor = conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor)
        if search:
            query = "SELECT * FROM installed_apps WHERE IPAddress ILIKE %s OR ComputerName ILIKE %s OR DisplayName ILIKE %s"
            cursor.execute(query, (f"%{search}%", f"%{search}%", f"%{search}%"))
        else:
            query = "SELECT * FROM installed_apps"
            cursor.execute(query)
        return render_template('apps.html', data=cursor.fetchall(), search=search)
    except Exception as e:
        print(f"Error in /apps: {e}")
        return f"Error: {e}", 500
    finally:
        if cursor:
            cursor.close()
        if conn:
            conn.close()

@app.route('/create_vm', methods=['GET', 'POST'])
def create_vm():
    if request.method == 'POST':
        # Get all required form inputs
        vcenter_hostname = request.form['vcenter_hostname']
        vcenter_username = request.form['vcenter_username']
        vcenter_password = request.form['vcenter_password']
        datacenter_name = request.form['datacenter_name']
        cluster_name = request.form['cluster_name']
        template_name = request.form['template_name']
        vm_name = request.form['vm_name']
        vm_folder = request.form['vm_folder']
        network_name = request.form['network_name']
        datastore_name = request.form['datastore_name']
        vm_ip = request.form['vm_ip']
        vm_gateway = request.form['vm_gateway']
        vm_netmask = request.form['vm_netmask']
        cpu = request.form['cpu']
        ram = request.form['ram']
        disk_size = request.form['disk_size']
        disk_type = request.form['disk_type']

        # Run the Ansible playbook with all variables
        result = subprocess.run([
            'ansible-playbook', 'create_vm.yml',
            '-e', f'vcenter_hostname={vcenter_hostname}',
            '-e', f'vcenter_username={vcenter_username}',
            '-e', f'vcenter_password={vcenter_password}',
            '-e', f'datacenter_name={datacenter_name}',
            '-e', f'cluster_name={cluster_name}',
            '-e', f'template_name={template_name}',
            '-e', f'vm_name={vm_name}',
            '-e', f'vm_folder={vm_folder}',
            '-e', f'network_name={network_name}',
            '-e', f'datastore_name={datastore_name}',
            '-e', f'vm_ip={vm_ip}',
            '-e', f'vm_gateway={vm_gateway}',
            '-e', f'vm_netmask={vm_netmask}',
            '-e', f'cpu={cpu}',
            '-e', f'ram={ram}',
            '-e', f'disk_size={disk_size}',
            '-e', f'disk_type={disk_type}'
        ], capture_output=True, text=True)

        return render_template('create_vm.html', output=result.stdout + '\n' + result.stderr)

    return render_template('create_vm.html')

# Initialize database tables when the app starts
with app.app_context():
    init_db()

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=8080)
