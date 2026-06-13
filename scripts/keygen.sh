#!/usr/bin/env bash
# keygen.sh - Generate an SSH key pair and distribute it to all VMs in hosts.yml
# Usage: bash scripts/keygen.sh [--key-path ~/.ssh/id_ed25519]
set -euo pipefail

KEY_PATH="${1:-$HOME/.ssh/id_ed25519}"
HOSTS_FILE="$(dirname "$0")/../hosts.yml"

# Generate key if it doesn't exist
if [ ! -f "$KEY_PATH" ]; then
  echo "[+] Generating ED25519 key at $KEY_PATH ..."
  ssh-keygen -t ed25519 -f "$KEY_PATH" -N "" -C "vmware-ssh-manager"
else
  echo "[=] Key already exists at $KEY_PATH, skipping generation."
fi

echo ""
echo "[+] Public key:"
cat "${KEY_PATH}.pub"
echo ""

# Parse hosts.yml with Python (no extra dep) and copy key
python3 - <<EOF
import yaml, subprocess, sys
from pathlib import Path

with open("$HOSTS_FILE") as f:
    data = yaml.safe_load(f)

vms = data.get("vms", [])
key_pub = "$KEY_PATH" + ".pub"

for vm in vms:
    ip   = vm["ip"]
    user = vm["user"]
    print(f"[>] Copying key to {vm['name']} ({user}@{ip}) ...")
    result = subprocess.run(
        ["ssh-copy-id", "-i", key_pub,
         "-o", "StrictHostKeyChecking=no",
         f"{user}@{ip}"],
        capture_output=False,
    )
    if result.returncode != 0:
        print(f"[!] Failed for {vm['name']} - make sure password auth is enabled or the VM is reachable.")
    else:
        print(f"[+] Done: {vm['name']}")
EOF

echo ""
echo "[+] Key distribution complete."
echo "    You can now run: python connect.py list"
