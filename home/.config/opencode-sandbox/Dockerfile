FROM node:22-bookworm-slim

ARG UID=1000
ARG GID=1000
ARG OPENCODE_VERSION=1.18.29

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash \
    ca-certificates \
    curl \
    wget \
    git \
    git-lfs \
    openssh-client \
    gnupg \
    jq \
    less \
    file \
    tree \
    unzip \
    zip \
    xz-utils \
    tar \
    ripgrep \
    fd-find \
    fzf \
    procps \
    lsof \
    iproute2 \
    dnsutils \
    socat \
    sqlite3 \
    build-essential \
    gcc \
    g++ \
    clang \
    make \
    cmake \
    ninja-build \
    pkg-config \
    python3 \
    python3-dev \
    python3-pip \
    python3-venv \
    pipx \
    && rm -rf /var/lib/apt/lists/*

# Pin the CLI that exposes the JSON/SSE API used by opencode.nvim.
RUN npm install -g "opencode-ai@${OPENCODE_VERSION}" \
    && command -v opencode \
    && opencode --version

# node:22 already contains UID/GID 1000, so remove that user first.
# RUN userdel -r node 2>/dev/null || true; \
#     groupdel node 2>/dev/null || true; \
#     groupadd --gid "${GID}" dev; \
#     useradd \
#         --uid "${UID}" \
#         --gid "${GID}" \
#         --create-home \
#         --shell /bin/bash \
#         dev; \
#     echo "dev ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/dev; \
#     chmod 0440 /etc/sudoers.d/dev
RUN set -eu; \
    userdel -r node; \
    if getent group node >/dev/null; then groupdel node; fi; \
    groupadd --gid "${GID}" dev; \
    useradd \
        --uid "${UID}" \
        --gid "${GID}" \
        --create-home \
        --shell /bin/bash \
        dev; \
    mkdir -p \
        /home/dev/.config/opencode \
        /home/dev/.local/share/opencode \
        /home/dev/.local/state/opencode \
        /home/dev/.cache/opencode; \
    chown -R dev:dev /home/dev


USER dev

ENV HOME=/home/dev
ENV PATH="/home/dev/.local/bin:${PATH}"
ENV OPENCODE_DISABLE_AUTOUPDATE=true
ENV OPENCODE_CONFIG=/opt/opencode-defaults/opencode.jsonc
ENV OPENCODE_TUI_CONFIG=/opt/opencode-defaults/tui.json

WORKDIR /home/dev

ENTRYPOINT ["opencode"]
CMD ["serve", "--hostname", "0.0.0.0", "--port", "4097"]

HEALTHCHECK --interval=2s --timeout=3s --start-period=30s --retries=5 \
    CMD curl --fail --silent --max-time 2 --user "opencode:${OPENCODE_SERVER_PASSWORD}" http://127.0.0.1:4097/global/health >/dev/null || exit 1
