# Makefile — convenience targets for Packer + Ansible workflow
# Usage: make <target> [TOOLS=grafana,ollama,django]

TOOLS   ?= grafana,ollama,django
IMAGES  := ubuntu24 almalinux9 debian12

.PHONY: all init build-ubuntu24 build-almalinux9 build-debian12 \
        lint validate clean help

## Default: build all images
all: init build-ubuntu24 build-almalinux9 build-debian12

## Initialise Packer plugins for all templates
init:
	@for img in $(IMAGES); do \
	  echo "▶ packer init $$img"; \
	  cd packer/$$img && packer init . && cd ../..; \
	done

## Build Ubuntu 24.04 image
build-ubuntu24:
	cd packer/ubuntu24 && packer build -var "tools=$(TOOLS)" .

## Build AlmaLinux 9 image
build-almalinux9:
	cd packer/almalinux9 && packer build -var "tools=$(TOOLS)" .

## Build Debian 12 image
build-debian12:
	cd packer/debian12 && packer build -var "tools=$(TOOLS)" .

## Validate all Packer templates (no build)
validate:
	@for img in $(IMAGES); do \
	  echo "▶ packer validate $$img"; \
	  cd packer/$$img && packer validate -var "tools=$(TOOLS)" . && cd ../..; \
	done

## Lint Ansible playbooks and roles
lint:
	cd ansible && ansible-lint site.yml

## Run Ansible playbook locally (requires running target)
run-local:
	cd ansible && ansible-playbook site.yml \
	  -e "tools_to_install=$(TOOLS)" \
	  -e "target_host=local"

## Remove stopped build containers
clean:
	docker rm -f packer-ubuntu24-build packer-almalinux9-build packer-debian12-build 2>/dev/null || true

## Show this help
help:
	@grep -E '^##' Makefile | sed 's/## /  /'
