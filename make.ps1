# make.ps1 - PowerShell helper for vmware-ssh-manager
# Usage: .\make.ps1 <command> [options]
# Examples:
#   .\make.ps1 list
#   .\make.ps1 connect ubuntu-01
#   .\make.ps1 run nixos-01 "uname -a"
#   .\make.ps1 push ubuntu-01 .\file.txt /tmp/file.txt
#   .\make.ps1 pull ubuntu-01 /tmp/file.txt .\file.txt
#   .\make.ps1 inventory
#   .\make.ps1 keygen

param(
    [Parameter(Position=0, Mandatory=$true)]
    [string]$Command,

    [Parameter(Position=1)]
    [string]$Arg1,

    [Parameter(Position=2)]
    [string]$Arg2,

    [Parameter(Position=3)]
    [string]$Arg3
)

function Run-Python {
    param([string[]]$Args)
    & python connect.py @Args
}

switch ($Command) {
    "help" {
        Write-Host ""
        Write-Host "  vmware-ssh-manager (PowerShell)"
        Write-Host ""
        Write-Host "  .\make.ps1 install                        Install dependencies"
        Write-Host "  .\make.ps1 list                           List VMs with status"
        Write-Host "  .\make.ps1 connect  <vm-name>             SSH into a VM"
        Write-Host "  .\make.ps1 run      <vm-name> <command>   Run remote command"
        Write-Host "  .\make.ps1 push     <vm-name> <local> <remote>"
        Write-Host "  .\make.ps1 pull     <vm-name> <remote> <local>"
        Write-Host "  .\make.ps1 keygen                         Generate + distribute SSH key"
        Write-Host "  .\make.ps1 inventory                      Generate Ansible hosts.ini"
        Write-Host ""
    }
    "install" {
        pip install pyyaml
    }
    "list" {
        Run-Python @("list")
    }
    "connect" {
        if (-not $Arg1) { Write-Host "[!] Usage: .\make.ps1 connect <vm-name>"; exit 1 }
        Run-Python @("connect", $Arg1)
    }
    "run" {
        if (-not $Arg1 -or -not $Arg2) { Write-Host "[!] Usage: .\make.ps1 run <vm-name> <command>"; exit 1 }
        Run-Python @("run", $Arg1, $Arg2)
    }
    "push" {
        if (-not $Arg1 -or -not $Arg2 -or -not $Arg3) { Write-Host "[!] Usage: .\make.ps1 push <vm-name> <local> <remote>"; exit 1 }
        Run-Python @("push", $Arg1, $Arg2, $Arg3)
    }
    "pull" {
        if (-not $Arg1 -or -not $Arg2 -or -not $Arg3) { Write-Host "[!] Usage: .\make.ps1 pull <vm-name> <remote> <local>"; exit 1 }
        Run-Python @("pull", $Arg1, $Arg2, $Arg3)
    }
    "keygen" {
        bash scripts/keygen.sh
    }
    "inventory" {
        python generate_inventory.py
    }
    default {
        Write-Host "[!] Unknown command: $Command. Run '.\make.ps1 help' for usage."
        exit 1
    }
}
