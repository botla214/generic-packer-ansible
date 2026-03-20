# Packer + Ansible: Multi-Tool, Multi-OS Docker Image Builder

## Overview

Builds Docker images for **Ubuntu 24**, **AlmaLinux 9**, and **Debian 12**,
installing any combination of **Grafana**, **Ollama**, and **Django** via
fully generic, loosely-coupled Ansible roles.

```
packer-ansible/
├── packer/
│   ├── ubuntu24/        # Packer template for Ubuntu 24.04
│   ├── almalinux9/      # Packer template for AlmaLinux 9
│   └── debian12/        # Packer template for Debian 12
└── ansible/
    ├── roles/
    │   ├── grafana/     # Grafana install role
    │   ├── ollama/      # Ollama install role
    │   └── django/      # Django install role
    ├── group_vars/      # Per-OS variable overrides
    ├── inventory/       # Inventory (local Docker connection)
    └── site.yml         # Master playbook
```

## Quick Start

### Prerequisites
- [Packer](https://developer.hashicorp.com/packer/install) >= 1.9
- [Ansible](https://docs.ansible.com/ansible/latest/installation_guide/) >= 2.14
- Docker installed and running

### Build a single image
```bash
# Ubuntu 24 with Grafana + Django
cd packer/ubuntu24
packer init .
packer build -var 'tools=grafana,django' .

# AlmaLinux 9 with all tools
cd packer/almalinux9
packer build -var 'tools=grafana,ollama,django' .

# Debian 12 with Ollama only
cd packer/debian12
packer build -var 'tools=ollama' .
```

### Build all images
```bash
./build-all.sh
```

### Run Ansible standalone (against running container)
```bash
cd ansible
ansible-playbook site.yml -i inventory/hosts.yml \
  -e "target_host=local tools_to_install=grafana,ollama"
```

## Design Principles

| Principle | Implementation |
|-----------|---------------|
| **Loose coupling** | Tools are independent roles; no role depends on another |
| **Generic** | OS differences handled via `group_vars`; roles use abstractions |
| **Composable** | Pass `tools` var to install any subset |
| **Idempotent** | All roles are safe to run multiple times |
| **Extensible** | Add a new tool = add a new role + entry in `site.yml` |
