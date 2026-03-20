# packer/ubuntu24/main.pkr.hcl
# Builds a Docker image based on Ubuntu 24.04 with selected tools installed via Ansible.

packer {
  required_version = ">= 1.9.0"
  required_plugins {
    docker = {
      source  = "github.com/hashicorp/docker"
      version = ">= 1.0.8"
    }
    ansible = {
      source  = "github.com/hashicorp/ansible"
      version = ">= 1.1.0"
    }
  }
}

# ── Variables ─────────────────────────────────────────────────────────────────

variable "tools" {
  type        = string
  default     = "grafana,ollama,django"
  description = "Comma-separated list of tools to install: grafana, ollama, django"
}

variable "image_tag" {
  type    = string
  default = "latest"
}

variable "base_image" {
  type    = string
  default = "ubuntu:24.04"
}

# ── Locals ────────────────────────────────────────────────────────────────────

locals {
  image_name  = "packer-ubuntu24-tools"
  os_family   = "debian"  # used by Ansible group_vars
  ansible_dir = "${path.root}/../../ansible"
}

# ── Source ────────────────────────────────────────────────────────────────────

source "docker" "ubuntu24" {
  image  = var.base_image
  commit = true

  # Systemd-compatible run flags
  run_command = [
    "-d", "-i", "-t",
    "--name", "packer-ubuntu24-build",
    "{{.Image}}"
  ]

  changes = [
    "LABEL maintainer=packer-ansible",
    "LABEL os=ubuntu24",
    "ENV DEBIAN_FRONTEND=noninteractive",
    "EXPOSE 3000 11434 8000",
    "CMD [\"/bin/bash\"]"
  ]
}

# ── Build ─────────────────────────────────────────────────────────────────────

build {
  name    = "ubuntu24"
  sources = ["source.docker.ubuntu24"]

  # Bootstrap: install Python + dependencies for Ansible
  provisioner "shell" {
    inline = [
      "apt-get update -qq",
      "apt-get install -y --no-install-recommends python3 python3-pip sudo curl gnupg2 ca-certificates",
      "ln -sf /usr/bin/python3 /usr/bin/python"
    ]
  }

  # Run Ansible playbook
  provisioner "ansible" {
    playbook_file = "${local.ansible_dir}/site.yml"
    user          = "root"

    extra_arguments = [
      "--extra-vars", "tools_to_install=${var.tools}",
      "--extra-vars", "os_family=${local.os_family}",
      "--extra-vars", "ansible_python_interpreter=/usr/bin/python3",
      "-v"
    ]

    ansible_env_vars = [
      "ANSIBLE_HOST_KEY_CHECKING=False",
      "ANSIBLE_ROLES_PATH=${local.ansible_dir}/roles"
    ]
  }

  # Tag the resulting image
  post-processor "docker-tag" {
    repository = local.image_name
    tags       = [var.image_tag, "ubuntu24"]
  }
}
