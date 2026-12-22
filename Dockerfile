FROM ubuntu:26.04

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    gh \
    git \
    jq \
    less \
    openssh-client \
    procps \
    python3 \
    ripgrep \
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

ENV LANG=C.UTF-8 \
    DISABLE_AUTOUPDATER=1

RUN userdel -r ubuntu \
    && useradd -m -s /bin/bash -u 1000 -U agent \
    && install -d -o agent -g agent /work

COPY --chmod=755 entrypoint.sh /usr/local/bin/entrypoint.sh

USER agent
WORKDIR /work
ENTRYPOINT ["tini", "--", "entrypoint.sh"]
