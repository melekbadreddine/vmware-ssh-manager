# vmware-ssh-manager

A lightweight, reusable CLI to manage SSH connections to VMware VMs from Windows (PowerShell, WSL, or Git Bash).

Supports NixOS, Ubuntu, and any Linux VM. Inventory is compatible with Ansible out of the box.

---

## Features

- Connect to any VM by name with a single command
- Run remote commands without opening a full session
- Push/pull files over SCP
- Check VM reachability status at a glance
- Auto-generate Ansible `hosts.ini` from your inventory

---

## Prerequisites

- Python 3.8+
- OpenSSH client (`ssh`, `scp`, `ssh-copy-id`) available in your PATH
  - Windows: enable via **Settings > Optional Features > OpenSSH Client**
  - WSL/Git Bash: included by default

```bash
pip install pyyaml
```

---

## Setup

### 1. Clone the repo

```bash
git clone https://github.com/melekbadreddine/vmware-ssh-manager
cd vmware-ssh-manager
```

### 2. Edit `hosts.yml`

```yaml
vms:
  - name: ubuntu-01
    ip: 192.168.1.101
    user: melek
    os: ubuntu
    key: ~/.ssh/id_ed25519
    groups:
      - webservers

  - name: nixos-01
    ip: 192.168.1.102
    user: melek
    os: nixos
    key: ~/.ssh/id_ed25519
    groups:
      - devboxes
```

### 3. Generate and distribute your SSH key

```bash
# Linux / WSL / Git Bash
make keygen

# PowerShell
.\make.ps1 keygen
```

This generates `~/.ssh/id_ed25519` (if it doesn't exist) and runs `ssh-copy-id` on every VM in your inventory. You'll be prompted for each VM's password once.

---

## Usage

### List VMs

```bash
make list
# or
python connect.py list
```

```
NAME                 IP                 OS         USER         STATUS
----------------------------------------------------------------------
ubuntu-01            192.168.1.101      ubuntu     melek        UP
nixos-01             192.168.1.102      nixos      melek        DOWN
```

### Connect (interactive SSH)

```bash
make connect VM=ubuntu-01
# PowerShell
.\make.ps1 connect ubuntu-01
```

### Run a remote command

```bash
make run VM=nixos-01 CMD="uname -a"
# PowerShell
.\make.ps1 run nixos-01 "uname -a"
```

### Push a file

```bash
make push VM=ubuntu-01 LOCAL=./deploy.sh REMOTE=/tmp/deploy.sh
.\make.ps1 push ubuntu-01 .\deploy.sh /tmp/deploy.sh
```

### Pull a file

```bash
make pull VM=ubuntu-01 REMOTE=/etc/nginx/nginx.conf LOCAL=./nginx.conf
.\make.ps1 pull ubuntu-01 /etc/nginx/nginx.conf ./nginx.conf
```

### Generate Ansible inventory

```bash
make inventory
# produces hosts.ini
```

```ini
[all]
ubuntu-01 ansible_host=192.168.1.101 ansible_user=melek ...
nixos-01  ansible_host=192.168.1.102 ansible_user=melek ...

[webservers]
ubuntu-01 ...

[devboxes]
nixos-01 ...
```

Use it directly with Ansible:

```bash
ansible -i hosts.ini all -m ping
ansible-playbook -i hosts.ini playbook.yml
```

---

## Project structure

```
vmware-ssh-manager/
├── hosts.yml               # VM inventory (edit this)
├── connect.py              # CLI entrypoint
├── generate_inventory.py   # Ansible inventory generator
├── scripts/
│   └── keygen.sh           # SSH key generation + distribution
├── Makefile                # Linux / WSL / Git Bash shortcuts
├── make.ps1                # PowerShell equivalent
└── README.md
```

---

## Roadmap

- [ ] Multi-key support per VM
- [ ] `run-all` command to broadcast a command to all VMs
- [ ] Port forwarding shortcut (`tunnel` command)
- [ ] VMware REST API integration for VM power state
