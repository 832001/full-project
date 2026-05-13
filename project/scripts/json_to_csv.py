#!/usr/bin/env python3
import os
import sys
import json
import csv

input_dir = sys.argv[1] if len(sys.argv) > 1 else "/tmp/winrm_output"

system_data = []
app_data = []

for filename in os.listdir(input_dir):
    if not filename.endswith(".json"):
        continue
    filepath = os.path.join(input_dir, filename)
    with open(filepath, "r") as f:
        try:
            data = json.load(f)
            # The JSON is from ConvertTo-Json in PowerShell and will be a dict with keys 'System' and 'Apps'
            if "System" not in data or "Apps" not in data:
                print(f"⚠️ Skipping {filename}: missing 'System' or 'Apps' key.")
                continue
            system_data.append(data["System"])
            app_data.extend(data["Apps"])
        except Exception as e:
            print(f"⚠️ Failed to process {filename}: {e}")

if not system_data:
    print("⚠️ No system info to write.")
else:
    with open(os.path.join(input_dir, "system_info.csv"), "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=system_data[0].keys())
        writer.writeheader()
        writer.writerows(system_data)
    print(f"✅ system_info.csv saved to {input_dir}")

if not app_data:
    print("⚠️ No app info to write.")
else:
    with open(os.path.join(input_dir, "installed_apps.csv"), "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=app_data[0].keys())
        writer.writeheader()
        writer.writerows(app_data)
    print(f"✅ installed_apps.csv saved to {input_dir}")
