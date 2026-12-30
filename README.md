# myconfigs

My Arch Linux + Sway setup. Everything in `home/` sits at the same path it has in `~`.

Neovim lives in its own repo: [nvim-config](https://github.com/kaique-m-oliveira/nvim-config).

**Rebuilding a machine?** Follow [CLAUDE.md](CLAUDE.md), or clone this repo, start Claude Code in it and ask it to.

## What's here

| Path in `home/` | What it is |
|---|---|
| `.config/sway` | Window manager |
| `.config/waybar`, `.config/wofi` | Bar and app launcher |
| `.config/wezterm` | Terminal, with vim-style copy mode on `Ctrl+Shift+Space` |
| `.config/foot/clipboard.ini`, `.local/bin/clipboard-history` | Clipboard history popup |
| `.config/tmux` | tmux |
| `.config/ranger`, `.config/xdg-desktop-portal*` | ranger as the file picker for Firefox and other apps. When saving, `s` saves into the current folder |
| `.config/zathura`, `.config/swayimg` | PDF and image viewers |
| `.zshrc`, `.zprofile`, `.p10k.zsh` | Shell and prompt |
| `.config/aerc`, `.config/xournalpp`, `.config/OpenTabletDriver` | Mail client, PDF notes, drawing tablet |
| `.config/opencode`, `.config/opencode-sandbox` | opencode, and running it inside Docker |
| `.config/mimeapps.list`, `.latexmkrc`, `.condarc` | Default apps, LaTeX and conda |
| `personal/code/linux/zathura-shelf` | Named groups of PDFs as Sway tabs, used by the zathura shortcuts |
| `.local/bin/x-terminal-emulator` | Opens WezTerm for apps that don't know about it |
| `.local/bin/zathura_cut.sh` | Cuts a page range out of a PDF |

Outside `home/`: `packages/` lists what is installed (pacman, AUR, Flatpak, conda, Ollama models,
Neovim plugin versions), `system/` holds the changed files from `/etc`, and `templates/` has the SSH tunnel
service without its server.

## Clipboard history

A fast popup over [cliphist](https://github.com/sentriz/cliphist) with fuzzy search and image previews,
opened with `Ctrl+Alt+h`. It is a shell script running `fzf` in a `foot` window.

| Key | Action |
|---|---|
| `j` / `k`, `g` / `G`, `Ctrl+d` / `Ctrl+u` | Move |
| `/` | Fuzzy search (`Esc` goes back to `j`/`k` and keeps the results) |
| `Enter` or `Esc` | Copy and close |
| `q` or `Ctrl+Alt+h` | Close without copying |

Needs `cliphist`, `wl-clipboard`, `fzf`, `foot`, `chafa`, and these pieces of the Sway config:
the two `wl-paste --watch cliphist store` lines, the `Ctrl+Alt+h` shortcut and its `for_window` rule.

## Updating this repo

`./update.sh` copies the current version of every tracked file and regenerates the package lists.
Check `git diff`, then commit. A new config file has to be added by hand once.

This repo is public: no keys, tokens, email accounts or server names.
