# Use latest Ubuntu LTS base image
FROM ubuntu:rolling AS builder

# Non-interactive apt and auto-restart services after upgrade (needrestart)
ENV DEBIAN_FRONTEND=noninteractive \
    NEEDRESTART_MODE=a

# Install strip tool (binutils) and any helpers (curl, unzip) without extra recommends
RUN apt-get update && apt-get install -y --no-install-recommends \
    binutils curl unzip ca-certificates && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Stage 1: 1Password CLI (op) source
FROM 1password/op:2 AS opcli

# Strip debug symbols from the 1Password CLI binary to reduce size
# RUN strip --strip-unneeded /usr/local/bin/op

# Use latest Ubuntu LTS base image
FROM ubuntu:rolling AS final

# Update OS and install required tools (curl, gnupg, ca-certificates)
RUN apt-get update && apt-get upgrade -y && \
    apt-get install -y --no-install-recommends curl gnupg ca-certificates

# Copy 1Password CLI
COPY --from=opcli /usr/local/bin/op /usr/local/bin/op

# Cleanup APT caches to reduce image size
RUN   apt-get clean && rm -rf /var/lib/apt/lists/*
