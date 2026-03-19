# Packer

## build commands

```bash
cd packer

packer init .

packer build -var "base_image=ubuntu:24.04" -var "tool=grafana" main.pkr.hcl
```
