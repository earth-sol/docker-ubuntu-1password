# Use latest Ubuntu LTS minimal base image
FROM ubuntu:latest

# Avoid interactive prompts and auto-restart services during apt operations
ENV DEBIAN_FRONTEND=noninteractive
ENV NEEDRESTART_MODE=a

# Update package lists and upgrade installed packages
RUN apt-get update && apt-get upgrade -y

# Install required tools for adding repository and setting up debsig policy
RUN apt-get install -y --no-install-recommends curl gnupg debsig-verify debian-keyring

# Add 1Password repository and its signing key
RUN curl -sS https://downloads.1password.com/linux/keys/1password.asc | \
      gpg --dearmor -o /usr/share/keyrings/1password-archive-keyring.gpg && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/1password-archive-keyring.gpg] https://downloads.1password.com/linux/debian/$(dpkg --print-architecture) stable main" | \
      tee /etc/apt/sources.list.d/1password.list

# Create debsig policy directory for 1Password
RUN mkdir -p /etc/debsig/policies/2FAF6A98 \
    && mkdir -p /usr/share/debsig/keyrings/2FAF6A98

# Add the signing key to debsig keyrings
RUN cp /usr/share/keyrings/1password-archive-keyring.gpg /usr/share/debsig/keyrings/2FAF6A98/debsig.gpg

# Add the debsig policy file for 1Password CLI
RUN echo '<?xml version="1.0"?> \
<!DOCTYPE Policy SYSTEM "http://www.debian.org/debsig/1.0/policy.dtd"> \
<Policy xmlns="http://www.debian.org/debsig/1.0/"> \
  <Origin Name="1Password" id="2FAF6A98"/> \
  <Selection> \
    <Required Type="origin" id="2FAF6A98"/> \
  </Selection> \
  <Verification MinOptional="0"> \
    <Required Type="origin" id="2FAF6A98"/> \
  </Verification> \
</Policy>' > /etc/debsig/policies/2FAF6A98/1password.pol

# Enable debsig-verify enforcement for 1Password CLI
RUN debsig-verify -v

# Update package lists and install 1Password CLI with enforced signature verification
RUN apt-get update && apt-get install -y 1password-cli && \
    apt-get clean && rm -rf /var/lib/apt/lists/*
