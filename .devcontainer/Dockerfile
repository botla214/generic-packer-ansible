FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

# Avoid prompts
ENV DEBIAN_FRONTEND=noninteractive

# Install dependencies
RUN apt-get update && apt-get install -y \
    curl \
    unzip \
    python3 \
    python3-pip \
    sshpass \
    git \
    software-properties-common \
    ansible \
    && rm -rf /var/lib/apt/lists/*

# Install Packer
RUN curl -fsSL https://releases.hashicorp.com/packer/1.10.0/packer_1.10.0_linux_amd64.zip -o packer.zip \
    && unzip packer.zip \
    && mv packer /usr/local/bin/ \
    && rm packer.zip

# Verify installations
RUN packer version && ansible --version