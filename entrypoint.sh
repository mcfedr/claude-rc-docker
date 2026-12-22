#!/bin/bash
set -e

# Toolchains live in the home volume, so these only do work on first start.
fnm default >/dev/null 2>&1 \
    || { fnm install --lts --progress never && fnm default lts-latest; } \
    || echo "Installing Node failed"
rustup default >/dev/null 2>&1 \
    || { rustup toolchain install stable --profile minimal -c clippy -c rustfmt && rustup default stable; } \
    || echo "Installing Rust failed"

while ! claude auth status >/dev/null 2>&1; do
    echo "Not logged in to Claude. Press enter to log in."
    read -r
    claude auth login || true
done

# Each session's shells pick their own Node version.
eval "$(fnm env --log-level error --shell bash)"
exec env -u FNM_MULTISHELL_PATH claude remote-control --spawn=same-dir "$@"
