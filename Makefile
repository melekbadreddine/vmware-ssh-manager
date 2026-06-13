.PHONY: help list connect run push pull keygen inventory install

PYTHON := python3
VM     ?= ubuntu-01
CMD    ?= uptime
LOCAL  ?= ./file.txt
REMOTE ?= /tmp/file.txt

help:
	@echo ""
	@echo "  vmware-ssh-manager"
	@echo ""
	@echo "  make install              Install Python dependencies"
	@echo "  make list                 List VMs with status (UP/DOWN)"
	@echo "  make connect   VM=<name>  SSH into a VM"
	@echo "  make run       VM=<name> CMD='<command>'  Run remote command"
	@echo "  make push      VM=<name> LOCAL=<path> REMOTE=<path>"
	@echo "  make pull      VM=<name> REMOTE=<path> LOCAL=<path>"
	@echo "  make keygen               Generate SSH key + distribute to all VMs"
	@echo "  make inventory            Generate Ansible hosts.ini"
	@echo ""

install:
	pip install pyyaml

list:
	$(PYTHON) connect.py list

connect:
	$(PYTHON) connect.py connect $(VM)

run:
	$(PYTHON) connect.py run $(VM) "$(CMD)"

push:
	$(PYTHON) connect.py push $(VM) $(LOCAL) $(REMOTE)

pull:
	$(PYTHON) connect.py pull $(VM) $(REMOTE) $(LOCAL)

keygen:
	bash scripts/keygen.sh

inventory:
	$(PYTHON) generate_inventory.py
