# Use latest Ubuntu LTS minimal base image (ubuntu:latest points to latest LTS)}
FROM ubuntu:rolling

# Non-interactive apt and auto-restart services after upgrades
ENV DEBIAN_FRONTEND=noninteractive \
    NEEDRESTART_MODE=a

# Update OS packages to latest, install dependencies for 1Password CLI installation
# - curl and gpg are needed to add 1Password apt repo and keys
# - Upgrade system packages to get latest security updates (no version pinning)
RUN apt-get update && apt-get upgrade -y && \ 
    apt-get install -y --no-install-recommends ca-certificates curl gnupg && \
    # Add the 1Password apt repository GPG key
    curl -sS https://downloads.1password.com/linux/keys/1password.asc | \
      gpg --dearmor -o /usr/share/keyrings/1password-archive-keyring.gpg && \
    # Enable 1Password official apt repository (stable channel)
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/1password-archive-keyring.gpg] \
      https://downloads.1password.com/linux/debian/amd64 stable main" > /etc/apt/sources.list.d/1password.list && \
    # Add 1Password debsig-verify policy to enforce package signature verification
    mkdir -p /etc/debsig/policies/AC2D62742012EA22/ && \
    curl -sS https://downloads.1password.com/linux/debian/debsig/1password.pol -o \
      /etc/debsig/policies/AC2D62742012EA22/1password.pol && \
    mkdir -p /usr/share/debsig/keyrings/AC2D62742012EA22/ && \
    curl -sS https://downloads.1password.com/linux/keys/1password.asc | \
      gpg --dearmor -o /usr/share/debsig/keyrings/AC2D62742012EA22/debsig.gpg && \
    # Install 1Password CLI from the new repository (pulls latest version)
    apt-get update && apt-get install -y 1password-cli && \
    # Clean up apt caches to reduce image size
    apt-get clean && rm -rf /var/lib/apt/lists/*

# The container continues to run as root by default (no USER change) for cases where root privileges are required.
# (Environment variables like OP_SERVICE_ACCOUNT_TOKEN can be provided at runtime to configure 1Password CLI as needed.)
