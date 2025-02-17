# Use latest Ubuntu LTS base image
FROM ubuntu:latest

# Non-interactive apt and auto-restart services after upgrade (needrestart)
ENV DEBIAN_FRONTEND=noninteractive \
    NEEDRESTART_MODE=a

# Update OS and install required tools (curl, gnupg, ca-certificates)
RUN apt-get update && apt-get upgrade -y && \
    apt-get install -y --no-install-recommends curl gnupg ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# Install the latest Go version manually from the official website
RUN set -eux; \
    GO_VERSION=$(curl -sSL https://go.dev/VERSION?m=text | head -n1); \
    curl -fsSL "https://dl.google.com/go/${GO_VERSION}.linux-amd64.tar.gz" -o /tmp/go.tgz; \
    tar -C /usr/local -xzf /tmp/go.tgz; \
    rm /tmp/go.tgz; \
    /usr/local/go/bin/go version

# Ensure Go is available in the system PATH
ENV PATH="/usr/local/go/bin:${PATH}"

# Verify installation
RUN go version

# Update critical Go modules to patched versions (crypto, net)
ENV PATH="/usr/local/go/bin:${PATH}"
RUN set -eux; \
    mkdir /tmp/gomod && cd /tmp/gomod && go mod init temp; \
    # Fetch patched modules
    go get golang.org/x/crypto@v0.31.0 golang.org/x/net@v0.33.0; \
    cd / && rm -rf /tmp/gomod

# Add 1Password apt repository and install 1Password CLI
RUN apt-get update && apt-get install -y --no-install-recommends curl gnupg && \
    # Import 1Password GPG key to keyring
    curl -sS https://downloads.1password.com/linux/keys/1password.asc | \
        gpg --dearmor -o /usr/share/keyrings/1password-archive-keyring.gpg && \
    # Add 1Password apt repo (signed-by the imported key)
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/1password-archive-keyring.gpg] \
https://downloads.1password.com/linux/debian/$(dpkg --print-architecture) stable main" > \
        /etc/apt/sources.list.d/1password.list && \
    # Configure debsig-verify policy for 1Password packages
    mkdir -p /etc/debsig/policies/AC2D62742012EA22/ && \
    curl -sS https://downloads.1password.com/linux/debian/debsig/1password.pol -o \
        /etc/debsig/policies/AC2D62742012EA22/1password.pol && \
    mkdir -p /usr/share/debsig/keyrings/AC2D62742012EA22 && \
    cp /usr/share/keyrings/1password-archive-keyring.gpg \
       /usr/share/debsig/keyrings/AC2D62742012EA22/debsig.gpg && \
    # Install 1Password CLI
    apt-get update && apt-get install -y --no-install-recommends 1password-cli && \
    # Cleanup APT caches to reduce image size
    apt-get clean && rm -rf /var/lib/apt/lists/*
