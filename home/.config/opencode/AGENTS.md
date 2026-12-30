# AGENTS.md — global opencode config (`~/.config/opencode`)

This dir is the **global scope**. Project `opencode.json(c)` + `.opencode/` merge over it (not replace). Edits here affect every project.

## Current state (verified 2026-10-17, binary `v2.0.32`)

- `opencode.jsonc` (`0644`) — only runtime config (`$schema: https://opencode.ai/config.json`). Defines singular `provider.ollama` (`npm: @ai-sdk/openai-compatible`, `name: Ollama (local)`, `options.baseURL: {env:OLLAMA_BASE_URL}`) with 5 models (`qwen3:8b`, `qwen3.5:9b`, `gemma4:latest`, `gemma4:e2b`, `deepseek-ocr:latest`). This is what `opencode debug config` loads (displayed normalized as `providers.ollama.package` / `settings`, with `baseURL` resolved to `http://127.0.0.1:11434/v1`); `opencode models` resolves `ollama/*`. The catalog also lists `openai/*` (auth in `data/auth.json`) and built-in `opencode/*` models — those are not defined here.
- `cli.json` (`0600`, `$schema: https://opencode.ai/v2/cli.json`) — v2 UI config: `theme.name: tokyonight`; `session.permissions: prompt`, `session.sidebar: hide`; `keybinds.app.exit` (`<leader>q`), `session.tab.previous`/`next` (`<leader>h`/`<leader>l`), `session.tab.select.1-10` (`<leader>1-0`).
- `tui.json` (`0644`, `$schema: https://opencode.ai/tui.json`, `theme: tokyonight`) — legacy v1 UI file with only `keybinds.app_exit`. Do not copy keys between `cli.json` ↔ `tui.json` / `opencode.jsonc`; schemas and keybind IDs differ.
- `service.json` (`0600`) — managed by `opencode service` (server password). Do not edit or commit.
- `package.json` — only `@opencode/plugin@^2.0.32` types for authoring plugins (installed `2.0.32`; the V2 authoring package is `@opencode/plugin`, not V1's `@opencode-ai/plugin`). No scripts, build, test, or lint.
- No `agents/`, `commands/`, `skills/`, `plugins/` (also `modes/`, `tools/`, `themes/`) yet. Use plural dir names (singular works for back-compat). Prefer files over inlining: `agents/<name>.md`, `commands/<name>.md`, `skills/<name>/SKILL.md` (`SKILL.md` exact), `plugins/*`.
- Not a git repo, so `.gitignore` (`node_modules`, `package.json`, lockfiles, itself) is currently inert.

## Verify (run these, don't guess)

- `opencode --version` — binary version (npm plugin version is separate).
- `opencode debug config` — resolved runtime config sources.
- `opencode debug paths [<name>]` — locations (`db|home|data|config|cache|state|tmp|bin|log|repos`, single name only); `auth.json` lives under `data` (`~/.local/share/opencode/auth.json`).
- `opencode models` — valid `provider/model` IDs. `opencode mcp list|add` — MCP servers.
- `opencode upgrade [target] [--method curl]` — the V2 update path (channel `opencode.ai/update/api/latest/cli/npm`). Do **not** use `--method npm`: npm/GitHub `opencode-ai` / `@opencode-ai/*` are the **V1** line (1.19.x). Install lives at `~/.opencode/bin` (curl layout, PATH in `.zshrc`); restart the shared server after upgrading.
- After editing config: `opencode reload`; if the shared server doesn't pick it up, `opencode service restart` (or test with `opencode --standalone`).

## Hard constraints

- Strict validation: opencode **refuses to start** on unknown fields. Check `https://opencode.ai/config.json` before editing; v2 shapes differ from v1 (e.g. `mcp.servers.*` with `command: string[]`, `plugins[]`, `permissions[]` with `action`/`resource`/`effect`, `agents`, `commands`). Never reuse v1 singular `plugin`/`agent`/`command`/`mcp.<name>`/`permission` shapes.
- `model` needs provider prefix (`anthropic/...`, root default takes no `#variant`). Secrets as `{env:VAR}` or `{file:...}` — never paste keys into `opencode.jsonc`; auth via `opencode auth login`.
