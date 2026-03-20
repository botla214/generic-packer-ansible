#!/usr/bin/env bash
# build-all.sh — Build all OS images with specified tools
# Usage: ./build-all.sh [tools]
# Default tools: grafana,ollama,django

set -euo pipefail

TOOLS="${1:-grafana,ollama,django}"
IMAGES=(ubuntu24 almalinux9 debian12)

echo "================================================"
echo " Packer + Ansible Multi-OS Builder"
echo " Tools : ${TOOLS}"
echo " Images: ${IMAGES[*]}"
echo "================================================"

for image in "${IMAGES[@]}"; do
  echo ""
  echo "▶ Building: ${image} ..."
  pushd "packer/${image}" > /dev/null
    packer init .
    packer build -var "tools=${TOOLS}" .
  popd > /dev/null
  echo "✔ Done: ${image}"
done

echo ""
echo "✅ All images built successfully."
echo ""
echo "Run a container:"
echo "  docker run -it packer-${IMAGES[0]}-grafana:latest"
