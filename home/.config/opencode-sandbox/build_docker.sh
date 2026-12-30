#!/usr/bin/env bash
set -euo pipefail

directory="$(dirname "$(readlink -f "$0")")"

docker build \
    --pull \
    --build-arg UID="$(id -u)" \
    --build-arg GID="$(id -g)" \
    -t opencode-sandbox \
    -f "$directory/Dockerfile" \
    "$directory"
