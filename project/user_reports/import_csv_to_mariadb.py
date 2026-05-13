import mysql.connector
import csv
import os
import sys

def import_csv_to_mariadb(csv_file):
    if not os.path.exists(csv_file):
        print(f"❌ File not found: {csv_file}")
        return

    try:
        conn = mysql.connector.connect(
            host='localhost',
            user='root',
            password='mohamed111111',
            database='winrm'
        )
    except mysql.connector.Error as err:
        print(f"❌ Database connection error: {err}")
        return

    cursor = conn.cursor()

    # Create table if not exists
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS user_data (
            id INT AUTO_INCREMENT PRIMARY KEY,
            ip_address VARCHAR(50),
            computer_name VARCHAR(100),
            local_user VARCHAR(100),
            admin_user VARCHAR(100),
            rdp_user VARCHAR(100),
            ps_computer_name VARCHAR(100)
        )
    ''')

    row_count = 0

    with open(csv_file, newline='', encoding='utf-8') as f:
        reader = csv.DictReader(f)

        for row in reader:
            # Skip empty rows
            if not any(row.values()):
                continue

            ip_address = row.get('IPAddress', '').strip()
            computer_name = row.get('ComputerName', '').strip()
            local_user = row.get('LocalUsers', '').strip()
            admin_user = row.get('AdminUsers', '').strip()
            rdp_user = row.get('RDPUsers', '').strip()
            ps_computer_name = row.get('PSComputerName', '').strip()

            # Skip rows with all empty relevant fields
            if not (ip_address or computer_name or local_user or admin_user or rdp_user or ps_computer_name):
                continue

            try:
                cursor.execute('''
                    INSERT INTO user_data (
                        ip_address,
                        computer_name,
                        local_user,
                        admin_user,
                        rdp_user,
                        ps_computer_name
                    ) VALUES (%s, %s, %s, %s, %s, %s)
                ''', (
                    ip_address,
                    computer_name,
                    local_user,
                    admin_user,
                    rdp_user,
                    ps_computer_name
                ))
                row_count += 1
            except mysql.connector.Error as err:
                print(f"⚠️ Skipping row due to DB error: {err}")

    conn.commit()
    cursor.close()
    conn.close()
    print(f"✅ Imported {row_count} rows from {csv_file} into MariaDB.")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python3 import_csv_to_mariadb.py <csv_file>")
        sys.exit(1)

    csv_file = sys.argv[1]
    import_csv_to_mariadb(csv_file)
