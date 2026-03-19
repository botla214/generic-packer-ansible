packer {
  required_plugins {
    docker = {
      source  = "github.com/hashicorp/docker"
      version = "~> 1.0"
    }

    ansible = {
      source  = "github.com/hashicorp/ansible"
      version = "~> 1.1"
    }
  }
}


variable "base_image" {
  type    = string
  default = "ubuntu:24.04"
}

variable "tool" {
  type    = string
  default = "grafana"
}

source "docker" "linux" {
  image  = var.base_image
  commit = true
}

build {
  name    = "multi-tool-image"
  sources = ["source.docker.linux"]

  provisioner "shell" {
    inline = [
      "export DEBIAN_FRONTEND=noninteractive",
      "ln -fs /usr/share/zoneinfo/UTC /etc/localtime", #set timezone for monitoring tools
      "apt-get update || true",
      "apt-get install -y python3 python3-pip sudo ansible || true"
    ]
  }

  provisioner "ansible-local" {
    playbook_dir = "../ansible"

    playbook_file = "../ansible/playbook.yml"

    extra_arguments = [
      "--extra-vars", "tool=${var.tool}"
    ]
  }

  post-processor "docker-tag" {
  repository = "myorg/${var.tool}"
  tag        = ["${var.tool}"]
}
}