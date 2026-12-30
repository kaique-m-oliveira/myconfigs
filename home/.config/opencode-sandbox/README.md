# Project Sandbox

Build with `bash ~/.config/opencode-sandbox/build_docker.sh`.

Add this function to `.zshrc`:

```zsh
opencode-safe() {
    bash "$HOME/.config/opencode-sandbox/opencode-safe.sh" "$@"
}
```

Run from the project root. That exact physical directory, not a detected Git
root, is the only writable host bind mount. Nested host mounts are excluded.
The shared defaults directory is mounted read-only. The container root filesystem
is read-only; a project-specific Docker volume stores the container home,
credentials, sessions, dependencies and caches. `/tmp` is ephemeral and permits
execution because OpenTUI extracts and loads a native library there.

- `opencode-safe`: start the backend and attach its terminal UI inside Docker.
- `opencode-safe start`: start the backend without a terminal UI.
- `opencode-safe url`: print the running backend's host URL.
- `opencode-safe password`: print its API password (treat as a secret).
- `opencode-safe stop`: stop the backend, retaining sessions and credentials.

The API uses HTTP Basic authentication with username `opencode`. Docker assigns
an available loopback-only port per container. Query `url` again after a restart;
the port is not guaranteed to stay the same. Neovim integration must use this
endpoint and password, rather than a fixed global port. No Neovim changes are
made by these scripts.

Use `/connect` in the TUI to configure your model provider. Host credentials are
not mounted or copied. The backend remains running when you quit the TUI so
Neovim can keep using it. No container starts automatically after a reboot.

## Shared Defaults

Edit `~/.config/opencode/opencode.jsonc` for backend defaults and
`~/.config/opencode/tui.json` for terminal theme and keybinds. The host config
directory is mounted read-only at `/opt/opencode-defaults`. These files are
selected explicitly with `OPENCODE_CONFIG` and
`OPENCODE_TUI_CONFIG`; the container's normal config directory remains writable
for runtime needs. Project configuration can override defaults. Restart the
backend and TUI after changes: `opencode-safe stop`, then `opencode-safe`.
Run these commands from the same project directory after quitting the TUI.
No image rebuild or container recreation is needed for edits to these files.
Restart Neovim if the backend's published port changes.

Containers created with the old `~/.config/opencode-docker` mount must be
recreated once: stop the container, run `docker rm <container-name>`, then
run `opencode-safe` from its project directory. Keep the named home volume to
preserve credentials and sessions. Restart Neovim after recreation because the
API password changes and the published port may change.

`cli.json` is retained from the V2 setup but is not used by the pinned 1.x CLI.
V2 tab shortcuts have not been copied into the incompatible 1.x keybind format.

## Rebuilds And Persistence

An existing container does not inherit a rebuilt image or changed launch flags.
The launcher detects an image change and refuses to silently reuse it. Stop and
remove that named container, without deleting its `opencode-safe-<hash>-home`
volume, then relaunch to reuse the state. The launcher prints the container name.
Do the same after changing launch flags. UID/GID changes require a separate volume
ownership migration.

The old `opencode-<project>-<hash>` containers are not touched. Their V2 state is
not imported into these new 1.x volumes. Back them up before any manual removal.

## Security Boundary

This is filesystem isolation, not complete network isolation. Outbound access
is retained for model APIs and package downloads; host or LAN network services
may still be reachable. There is no Docker socket, host home, SSH agent or sudo
inside the sandbox. All capabilities are dropped and privilege escalation is
disabled. Do not launch from a broad directory or a project containing secrets
you do not want the agent to access. Containers share the host kernel and are
not an absolute defense against kernel/container-runtime vulnerabilities.

The Docker-managed state volume is intentionally writable outside the project;
the promise is that no other host directory is bind-mounted writable. Host-side
editors, build tools and project hooks remain outside this isolation boundary.
