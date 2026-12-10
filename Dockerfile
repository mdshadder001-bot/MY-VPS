
# ==========================================
# DARK KILLER - PREMIUM WEB TERMINAL
# Ubuntu 24.04 | Railway Deployment
# ==========================================

FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    PORT=8080 \
    TERMINAL_USER=darkkiller \
    TERMINAL_PASSWORD="DK-Terminal-9vQ!7mR#2xP" \
    HOME=/home/darkkiller \
    LANG=C.UTF-8 \
    TERM=xterm-256color

# Install Linux packages
RUN apt-get update && apt-get install -y --no-install-recommends \
    bash \
    ca-certificates \
    curl \
    wget \
    git \
    nano \
    vim-tiny \
    python3 \
    python3-pip \
    python3-venv \
    python-is-python3 \
    nodejs \
    npm \
    build-essential \
    gcc \
    g++ \
    make \
    php-cli \
    unzip \
    zip \
    tar \
    htop \
    tmux \
    mc \
    less \
    procps \
    iputils-ping \
    dnsutils \
    sudo \
    && rm -rf /var/lib/apt/lists/*

# Install ttyd Web Terminal
ARG TTYD_VERSION=1.7.7

RUN set -eux; \
    arch="$(dpkg --print-architecture)"; \
    case "$arch" in \
      amd64) ttyd_asset="ttyd.x86_64" ;; \
      arm64) ttyd_asset="ttyd.aarch64" ;; \
      *) echo "Unsupported architecture: $arch"; exit 1 ;; \
    esac; \
    curl -fL \
      "https://github.com/tsl0922/ttyd/releases/download/${TTYD_VERSION}/${ttyd_asset}" \
      -o /usr/local/bin/ttyd; \
    chmod +x /usr/local/bin/ttyd; \
    /usr/local/bin/ttyd --version

# Create Terminal User
RUN useradd --create-home --shell /bin/bash darkkiller \
    && mkdir -p /workspace \
    && chown -R darkkiller:darkkiller /workspace /home/darkkiller

# Working Directory
WORKDIR /workspace

# Run Terminal as non-root user
USER darkkiller

# Railway Port
EXPOSE 8080

# Start Web Terminal
CMD ["sh", "-c", "exec ttyd --writable --port \"${PORT:-8080}\" --credential \"${TERMINAL_USER}:${TERMINAL_PASSWORD}\" --title-fixed 'DARK KILLER — Web Terminal' bash"]
