#!/usr/bin/env python3
"""
vmware-ssh-manager - CLI to manage SSH connections to VMware VMs
Usage: python connect.py <command> [options]
"""

import argparse
import os
import subprocess
import sys
import socket
import yaml
from pathlib import Path


HOSTS_FILE = Path(__file__).parent / "hosts.yml"


def load_hosts():
    with open(HOSTS_FILE) as f:
        data = yaml.safe_load(f)
    return data.get("vms", [])


def find_vm(name, vms):
    for vm in vms:
        if vm["name"] == name:
            return vm
    return None


def expand_key(key_path):
    return str(Path(key_path).expanduser())


def ssh_connect(vm):
    key = expand_key(vm["key"])
    cmd = [
        "ssh",
        "-i", key,
        "-o", "StrictHostKeyChecking=no",
        "-o", "ConnectTimeout=5",
        f"{vm['user']}@{vm['ip']}",
    ]
    print(f"[>] Connecting to {vm['name']} ({vm['ip']}) ...")
    os.execvp("ssh", cmd)  # replaces current process with SSH session


def ssh_run(vm, command):
    key = expand_key(vm["key"])
    cmd = [
        "ssh",
        "-i", key,
        "-o", "StrictHostKeyChecking=no",
        "-o", "ConnectTimeout=5",
        f"{vm['user']}@{vm['ip']}",
        command,
    ]
    print(f"[>] Running on {vm['name']}: {command}")
    result = subprocess.run(cmd, capture_output=False)
    return result.returncode


def ssh_push(vm, local_path, remote_path):
    key = expand_key(vm["key"])
    cmd = [
        "scp",
        "-i", key,
        "-o", "StrictHostKeyChecking=no",
        "-r",
        local_path,
        f"{vm['user']}@{vm['ip']}:{remote_path}",
    ]
    print(f"[>] Pushing {local_path} -> {vm['name']}:{remote_path}")
    result = subprocess.run(cmd)
    return result.returncode


def ssh_pull(vm, remote_path, local_path):
    key = expand_key(vm["key"])
    cmd = [
        "scp",
        "-i", key,
        "-o", "StrictHostKeyChecking=no",
        "-r",
        f"{vm['user']}@{vm['ip']}:{remote_path}",
        local_path,
    ]
    print(f"[>] Pulling {vm['name']}:{remote_path} -> {local_path}")
    result = subprocess.run(cmd)
    return result.returncode


def check_host(ip, port=22, timeout=2):
    try:
        with socket.create_connection((ip, port), timeout=timeout):
            return True
    except (socket.timeout, ConnectionRefusedError, OSError):
        return False


def cmd_list(args, vms):
    print(f"{'NAME':<20} {'IP':<18} {'OS':<10} {'USER':<12} {'STATUS'}")
    print("-" * 70)
    for vm in vms:
        status = "\033[32mUP\033[0m" if check_host(vm["ip"]) else "\033[31mDOWN\033[0m"
        print(f"{vm['name']:<20} {vm['ip']:<18} {vm['os']:<10} {vm['user']:<12} {status}")


def cmd_connect(args, vms):
    vm = find_vm(args.name, vms)
    if not vm:
        print(f"[!] VM '{args.name}' not found in hosts.yml")
        sys.exit(1)
    if not check_host(vm["ip"]):
        print(f"[!] {vm['name']} ({vm['ip']}) is unreachable on port 22")
        sys.exit(1)
    ssh_connect(vm)


def cmd_run(args, vms):
    vm = find_vm(args.name, vms)
    if not vm:
        print(f"[!] VM '{args.name}' not found in hosts.yml")
        sys.exit(1)
    sys.exit(ssh_run(vm, args.command))


def cmd_push(args, vms):
    vm = find_vm(args.name, vms)
    if not vm:
        print(f"[!] VM '{args.name}' not found in hosts.yml")
        sys.exit(1)
    sys.exit(ssh_push(vm, args.local, args.remote))


def cmd_pull(args, vms):
    vm = find_vm(args.name, vms)
    if not vm:
        print(f"[!] VM '{args.name}' not found in hosts.yml")
        sys.exit(1)
    sys.exit(ssh_pull(vm, args.remote, args.local))


def main():
    parser = argparse.ArgumentParser(
        prog="connect.py",
        description="SSH manager for VMware VMs",
    )
    sub = parser.add_subparsers(dest="command", required=True)

    # list
    sub.add_parser("list", help="List all VMs with status")

    # connect
    p_conn = sub.add_parser("connect", help="Open SSH session to a VM")
    p_conn.add_argument("name", help="VM name from hosts.yml")

    # run
    p_run = sub.add_parser("run", help="Run a remote command on a VM")
    p_run.add_argument("name", help="VM name")
    p_run.add_argument("command", help="Command to run remotely")

    # push
    p_push = sub.add_parser("push", help="Copy local file/dir to VM")
    p_push.add_argument("name", help="VM name")
    p_push.add_argument("local", help="Local path")
    p_push.add_argument("remote", help="Remote destination path")

    # pull
    p_pull = sub.add_parser("pull", help="Copy file/dir from VM to local")
    p_pull.add_argument("name", help="VM name")
    p_pull.add_argument("remote", help="Remote source path")
    p_pull.add_argument("local", help="Local destination path")

    args = parser.parse_args()
    vms = load_hosts()

    dispatch = {
        "list": cmd_list,
        "connect": cmd_connect,
        "run": cmd_run,
        "push": cmd_push,
        "pull": cmd_pull,
    }
    dispatch[args.command](args, vms)


if __name__ == "__main__":
    main()
