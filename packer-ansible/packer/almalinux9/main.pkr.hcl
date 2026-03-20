# packer/almalinux9/main.pkr.hcl
# Builds a Docker image based on AlmaLinux 9 with selected tools installed via Ansible.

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
  default = "almalinux:9"
}

# ── Locals ────────────────────────────────────────────────────────────────────

locals {
  image_name  = "packer-almalinux9-tools"
  os_family   = "rhel"   # used by Ansible group_vars
  ansible_dir = "${path.root}/../../ansible"
}

# ── Source ────────────────────────────────────────────────────────────────────

source "docker" "almalinux9" {
  image  = var.base_image
  commit = true

  run_command = [
    "-d", "-i", "-t",
    "--name", "packer-almalinux9-build",
    "--privileged",
    "{{.Image}}"
  ]

  changes = [
    "LABEL maintainer=packer-ansible",
    "LABEL os=almalinux9",
    "EXPOSE 3000 11434 8000",
    "CMD [\"/bin/bash\"]"
  ]
}

# ── Build ─────────────────────────────────────────────────────────────────────

build {
  name    = "almalinux9"
  sources = ["source.docker.almalinux9"]

  # Bootstrap Python for Ansible
  provisioner "shell" {
    inline = [
      "dnf install -y python3 python3-pip sudo curl ca-certificates gnupg2",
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

  post-processor "docker-tag" {
    repository = local.image_name
    tags       = [var.image_tag, "almalinux9"]
  }
}
