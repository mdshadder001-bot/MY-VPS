# DARK KILLER — Premium Web Terminal
# Railway-ready Ubuntu 24.04 browser terminal.
# Set TERMINAL_PASSWORD in Railway Variables before deploying.

FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    PORT=8080 \
    TERMINAL_USER=darkkiller \
    HOME=/home/darkkiller \
    LANG=C.UTF-8 \
    TERM=xterm-256color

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

# Install ttyd (browser terminal). Supports amd64 and arm64.
ARG TTYD_VERSION=1.7.7
RUN set -eux; \
    arch="$(dpkg --print-architecture)"; \
    case "$arch" in \
      amd64) ttyd_asset="ttyd.x86_64" ;; \
      arm64) ttyd_asset="ttyd.aarch64" ;; \
      *) echo "Unsupported CPU architecture: $arch"; exit 1 ;; \
    esac; \
    curl -fL "https://github.com/tsl0922/ttyd/releases/download/${TTYD_VERSION}/${ttyd_asset}" \
      -o /usr/local/bin/ttyd; \
    chmod +x /usr/local/bin/ttyd; \
    /usr/local/bin/ttyd --version

# Create a non-root account for safer browser access.
RUN useradd --create-home --shell /bin/bash darkkiller \
    && mkdir -p /workspace \
    && chown -R darkkiller:darkkiller /workspace /home/darkkiller

WORKDIR /workspace
USER darkkiller

# Railway supplies PORT. A password is mandatory; configure it as a Railway Variable.
EXPOSE 8080

CMD ["sh", "-c", "if [ -z \"$TERMINAL_PASSWORD\" ]; then echo 'ERROR: Set TERMINAL_PASSWORD in Railway Variables.' >&2; exit 1; fi; exec ttyd --writable --port \"$PORT\" --credential \"$TERMINAL_USER:$TERMINAL_PASSWORD\" --title-fixed 'DARK KILLER — Web Terminal' bash"]
