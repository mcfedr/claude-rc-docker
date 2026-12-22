FROM ubuntu:26.04

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    gh \
    git \
    jq \
    less \
    libssl-dev \
    openssh-client \
    pkgconf \
    procps \
    python3 \
    ripgrep \
    rustup \
    tini \
    unzip \
    && rm -rf /var/lib/apt/lists/*

# https://code.claude.com/docs/en/setup
ADD --chmod=644 https://downloads.claude.ai/keys/claude-code.asc /etc/apt/keyrings/claude-code.asc
RUN echo "deb [signed-by=/etc/apt/keyrings/claude-code.asc] https://downloads.claude.ai/claude-code/apt/stable stable main" \
    > /etc/apt/sources.list.d/claude-code.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends claude-code \
    && rm -rf /var/lib/apt/lists/*

# https://github.com/Schniz/fnm/releases
ARG FNM_VERSION=1.39.0
ARG FNM_SHA256=4eaff58b2c5bf30d0934027572dd0b5bbb60d2a1af309230b53662d4b1d45599
RUN curl -fsSLo /tmp/fnm.zip "https://github.com/Schniz/fnm/releases/download/v$FNM_VERSION/fnm-arm64.zip" \
    && echo "$FNM_SHA256  /tmp/fnm.zip" | sha256sum -c - \
    && unzip -q /tmp/fnm.zip -d /usr/local/bin \
    && chmod 755 /usr/local/bin/fnm \
    && rm /tmp/fnm.zip

# https://dl.k8s.io/release/stable.txt
ARG KUBECTL_VERSION=1.37.4
RUN curl -fsSLo /usr/local/bin/kubectl "https://dl.k8s.io/release/v$KUBECTL_VERSION/bin/linux/arm64/kubectl" \
    && echo "$(curl -fsSL "https://dl.k8s.io/release/v$KUBECTL_VERSION/bin/linux/arm64/kubectl.sha256")  /usr/local/bin/kubectl" | sha256sum -c - \
    && chmod 755 /usr/local/bin/kubectl

# Bash reads BASH_ENV in non-interactive shells, which is what Claude's commands run in.
COPY --chmod=644 toolchains.sh /etc/profile.d/toolchains.sh
RUN echo '. /etc/profile.d/toolchains.sh' >> /etc/bash.bashrc

ENV LANG=C.UTF-8 \
    DISABLE_AUTOUPDATER=1 \
    BASH_ENV=/etc/profile.d/toolchains.sh

RUN userdel -r ubuntu \
    && useradd -m -s /bin/bash -u 1000 -U agent \
    && install -d -o agent -g agent /work

COPY --chmod=755 entrypoint.sh /usr/local/bin/entrypoint.sh

USER agent
WORKDIR /work
ENTRYPOINT ["tini", "--", "entrypoint.sh"]
