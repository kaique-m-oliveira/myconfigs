# myconfigs

My Arch Linux + Sway setup. Everything in `home/` sits at the same path it has in `~`.

Neovim lives in its own repo: [nvim-config](https://github.com/kaique-m-oliveira/nvim-config).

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
| `.local/bin/x-terminal-emulator` | Opens WezTerm for apps that don't know about it |
| `.local/bin/zathura_cut.sh` | Cuts a page range out of a PDF |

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

## Setting up a new machine

```sh
sudo pacman -S sway waybar wofi wezterm foot tmux ranger zathura zathura-pdf-mupdf swayimg \
    zsh zsh-autosuggestions zsh-syntax-highlighting fzf fd cliphist wl-clipboard chafa grim slurp jq \
    imagemagick mupdf-tools ttf-hack-nerd xdg-desktop-portal-gtk xdg-desktop-portal-wlr
yay -S zsh-theme-powerlevel10k-git xdg-desktop-portal-termfilechooser-hunkyburrito-git
```

Then copy the files into place. This overwrites existing ones, so back those up first:

```sh
cp -r home/. ~/
```

Some paths are specific to my machine (`/home/typhon`, monitor names in the Sway config).

## Updating this repo

Copies the current version of every tracked file from `~`:

```sh
git ls-files home | while read -r f; do cp ~/"${f#home/}" "$f"; done
git diff
```
