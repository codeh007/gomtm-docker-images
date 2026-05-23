# syntax=docker/dockerfile:1.7

FROM ubuntu:24.04

ARG USERNAME=code
ARG USER_UID=1000
ARG USER_GID=1000
ARG NODE_VERSION=26.2.0
ARG GO_VERSION=1.26.2
ARG NVM_VERSION=0.40.4
ARG OPENCLAW_VERSION=latest
ARG CODEX_VERSION=latest
ARG HERMES_AGENT_VERSION=latest

ENV DEBIAN_FRONTEND=noninteractive \
    SHELL=/bin/bash \
    LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8 \
    TZ=Asia/Shanghai \
    GOPATH=/go \
    GOROOT=/usr/local/go \
    NVM_DIR=/usr/local/nvm \
    UV_INSTALL_DIR=/usr/local/bin \
    UV_TOOL_BIN_DIR=/usr/local/bin \
    UV_TOOL_DIR=/opt/uv-tools \
    GOTOOLCHAIN=go1.26.2+auto

ENV PATH="/usr/local/nvm/versions/node/v${NODE_VERSION}/bin:/usr/local/go/bin:/go/bin:/home/${USERNAME}/.local/bin:/usr/local/bin:/usr/local/sbin:/usr/sbin:/usr/bin:/sbin:/bin"

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
      bash \
      ca-certificates \
      cmake \
      curl \
      dnsutils \
      docker-compose-v2 \
      docker.io \
      fontconfig \
      fonts-dejavu \
      fonts-liberation \
      gettext-base \
      gh \
      git \
      gnupg2 \
      inetutils-ping \
      iproute2 \
      iptables \
      jq \
      libatomic1 \
      libbz2-dev \
      libnss3 \
      libreadline-dev \
      libsqlite3-dev \
      libssl-dev \
      libx11-6 \
      libxcomposite1 \
      libxdamage1 \
      libxext6 \
      libxfixes3 \
      libxi6 \
      libxkbcommon0 \
      libxrandr2 \
      libxrender1 \
      locales \
      lsof \
      make \
      net-tools \
      netcat-openbsd \
      nftables \
      openssh-client \
      psmisc \
      procps \
      python3 \
      python3-dev \
      python3-pip \
      python3-venv \
      ripgrep \
      socat \
      sudo \
      tini \
      tor \
      unzip \
      wget \
      xauth \
      xvfb \
      zlib1g-dev \
    && locale-gen en_US.UTF-8 \
    && rm -rf /var/lib/apt/lists/*

RUN if getent passwd "${USER_UID}" >/dev/null; then \
      existing_user="$(getent passwd "${USER_UID}" | cut -d: -f1)"; \
      if [ "$existing_user" != "${USERNAME}" ]; then usermod -l "${USERNAME}" -d "/home/${USERNAME}" -m "$existing_user"; fi; \
    elif getent group "${USER_GID}" >/dev/null; then \
      existing_group="$(getent group "${USER_GID}" | cut -d: -f1)"; \
      useradd --uid "${USER_UID}" --gid "$existing_group" --create-home --shell /bin/bash "${USERNAME}"; \
    else \
      groupadd --gid "${USER_GID}" "${USERNAME}"; \
      useradd --uid "${USER_UID}" --gid "${USER_GID}" --create-home --shell /bin/bash "${USERNAME}"; \
    fi \
    && if ! getent group "${USERNAME}" >/dev/null; then groupmod -n "${USERNAME}" "$(getent group "${USER_GID}" | cut -d: -f1)"; fi \
    && usermod -aG sudo,docker "${USERNAME}" \
    && printf '%s ALL=(ALL) NOPASSWD:ALL\n' "${USERNAME}" > "/etc/sudoers.d/${USERNAME}" \
    && chmod 0440 "/etc/sudoers.d/${USERNAME}" \
    && mkdir -p /workspace "$GOPATH" "$NVM_DIR" \
    && chown -R "${USERNAME}:${USERNAME}" "/home/${USERNAME}" /workspace "$GOPATH" "$NVM_DIR"

RUN arch="$(dpkg --print-architecture)" \
    && case "$arch" in \
      amd64) go_arch=amd64 ;; \
      arm64) go_arch=arm64 ;; \
      *) echo "unsupported architecture: $arch" >&2; exit 1 ;; \
    esac \
    && curl -fsSL "https://go.dev/dl/go${GO_VERSION}.linux-${go_arch}.tar.gz" -o /tmp/go.tgz \
    && rm -rf /usr/local/go \
    && tar -C /usr/local -xzf /tmp/go.tgz \
    && rm -f /tmp/go.tgz \
    && go version

RUN curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/v${NVM_VERSION}/install.sh" -o /tmp/install-nvm.sh \
    && bash /tmp/install-nvm.sh \
    && rm -f /tmp/install-nvm.sh \
    && . "$NVM_DIR/nvm.sh" \
    && nvm install "${NODE_VERSION}" \
    && nvm alias default "${NODE_VERSION}" \
    && nvm use default \
    && npm install -g npm@latest \
    && if [ "${OPENCLAW_VERSION}" = "latest" ]; then npm install -g openclaw; else npm install -g "openclaw@${OPENCLAW_VERSION}"; fi \
    && if [ "${CODEX_VERSION}" = "latest" ]; then npm install -g @openai/codex; else npm install -g "@openai/codex@${CODEX_VERSION}"; fi \
    && node --version \
    && npm --version \
    && codex --version

RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
    && chmod 0755 /usr/local/bin/uv /usr/local/bin/uvx \
    && mkdir -p "$UV_TOOL_BIN_DIR" "$UV_TOOL_DIR" \
    && if [ "${HERMES_AGENT_VERSION}" = "latest" ]; then uv tool install --upgrade "hermes-agent[all]"; else uv tool install --upgrade "hermes-agent[all]==${HERMES_AGENT_VERSION}"; fi \
    && uv --version \
    && hermes --version \
    && command -v hermes-agent

WORKDIR /workspace
USER ${USERNAME}

CMD ["bash"]
