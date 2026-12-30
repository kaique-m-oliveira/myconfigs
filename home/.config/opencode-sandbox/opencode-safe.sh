#!/usr/bin/env bash
set -euo pipefail

action="${1:-attach}"
case "$action" in
    attach|start|url|password|stop) ;;
    *) printf 'Usage: opencode-safe [attach|start|url|password|stop]\n' >&2; exit 2 ;;
esac
if (( $# > 1 )); then
    printf 'Run from the project root; this launcher does not accept extra arguments.\n' >&2
    exit 2
fi

project="$(pwd -P)"
if [[ "$HOME/" == "$project/"* || "$project" == / ]]; then
    printf 'Refusing to mount your home directory or one of its ancestors.\n' >&2
    exit 1
fi
if [[ "$project" == *','* || "$project" == *$'\n'* ]]; then
    printf 'Project paths containing commas or newlines are not supported.\n' >&2
    exit 1
fi
hash="$(printf '%s' "$project" | sha256sum)"
name="opencode-safe-${hash:0:16}"
defaults="$HOME/.config/opencode"

if ! docker container inspect "$name" >/dev/null 2>&1; then
    case "$action" in
        url|password|stop)
            printf 'No sandbox exists for %s. Run opencode-safe first.\n' "$project" >&2
            exit 1
            ;;
    esac
    for file in opencode.jsonc tui.json; do
        test -r "$defaults/$file" || { printf 'Missing defaults: %s\n' "$defaults/$file" >&2; exit 1; }
    done
    password="$(openssl rand -hex 32)"
    docker create \
        --name "$name" \
        --label "opencode-safe.project=$project" \
        --init \
        --network bridge \
        --add-host host.docker.internal:host-gateway \
        --publish 127.0.0.1::4097 \
        --publish 127.0.0.1:1455:1455 \
        --cap-drop ALL \
        --security-opt no-new-privileges=true \
        --read-only \
        --tmpfs /tmp:rw,exec,nosuid,nodev,mode=1777 \
        --pids-limit 1024 \
        --shm-size 2g \
        --workdir "$project" \
        --mount "type=bind,src=$project,dst=$project,bind-recursive=disabled" \
        --mount "type=bind,src=$defaults,dst=/opt/opencode-defaults,readonly,bind-recursive=disabled" \
        --mount "type=volume,src=$name-home,dst=/home/dev" \
        --env "OPENCODE_SERVER_PASSWORD=$password" \
        --env OPENCODE_SERVER_USERNAME=opencode \
        --env OLLAMA_BASE_URL=http://host.docker.internal:11434/v1 \
        --env TERM=xterm-256color \
        --env COLORTERM=truecolor \
        opencode-sandbox >/dev/null
fi

if [[ "$action" == stop ]]; then
    exec docker stop "$name"
fi
if [[ "$action" == password ]]; then
    docker inspect --format '{{range .Config.Env}}{{println .}}{{end}}' "$name" |
        while IFS= read -r line; do
            case "$line" in OPENCODE_SERVER_PASSWORD=*) printf '%s\n' "${line#*=}" ;; esac
        done
    exit 0
fi
if [[ "$action" != url ]]; then
    image="$(docker image inspect --format '{{.Id}}' opencode-sandbox)"
    if [[ "$(docker inspect --format '{{.Image}}' "$name")" != "$image" ]]; then
        printf 'Sandbox uses an older image. Stop it and remove only the container, then relaunch.\nContainer: %s\nKeep volume: %s-home\n' "$name" "$name" >&2
        exit 1
    fi
    docker start "$name" >/dev/null
    for ((attempt = 0; attempt < 60; attempt++)); do
        state="$(docker inspect --format '{{.State.Status}} {{.State.Health.Status}}' "$name")"
        [[ "$state" == 'running healthy' ]] && break
        [[ "$state" != running* ]] && break
        sleep 1
    done
    if [[ "$state" != 'running healthy' ]]; then
        docker logs --tail 80 "$name" >&2
        printf 'Sandbox did not become healthy: %s\n' "$state" >&2
        exit 1
    fi
fi

endpoint="$(docker port "$name" 4097/tcp)"
if [[ "$endpoint" != 127.0.0.1:* ]]; then
    printf 'No localhost endpoint; start the sandbox first.\n' >&2
    exit 1
fi
if [[ "$action" == url ]]; then
    printf 'http://%s\n' "$endpoint"
    exit 0
fi
printf 'Container: %s\nAPI: http://%s\n' "$name" "$endpoint" >&2
[[ "$action" == start ]] && exit 0

# Both the TUI and its tools stay inside the container. Exiting the TUI leaves
# the API running for Neovim; use "opencode-safe stop" to stop it explicitly.
exec docker exec -it --workdir "$project" "$name" \
    opencode attach http://127.0.0.1:4097 --dir "$project"
