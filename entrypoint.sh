#!/bin/bash
set -e

while ! claude auth status >/dev/null 2>&1; do
    echo "Not logged in to Claude. Press enter to log in."
    read -r
    claude auth login || true
done

exec claude remote-control --spawn=same-dir "$@"
