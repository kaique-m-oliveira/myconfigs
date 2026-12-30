# Rebuilding this machine from this repo

For an agent (or a person) setting up a fresh Arch install to match the old one.
`README.md` describes the configs; this file is the procedure.

**Old machine:** AMD laptop with an NVIDIA RTX 4070 Mobile, GRUB, one ext4 root
partition, `/boot` on the EFI partition, a swap partition, user `typhon`, zsh, Sway started
from tty1 by `.zprofile`, timezone America/Sao_Paulo.

## Ground rules

- Keep the user name `typhon` if you can. If it differs, find the hardcoded paths first:
  `grep -rn /home/typhon home system`.
- Show the user each `sudo` command and what it does. Back up any existing file before replacing it.
- This repo is public. Never commit keys, passwords, tokens, email accounts or server names.
- Never copy an old `/etc/fstab`; the disk ids differ on every install.
- Prefer checking over assuming: package names and installers change.

## 1. System

Assumes a booted base install with network, `sudo` and `git`.

1. In `/etc/pacman.conf`, uncomment `[multilib]` and its `Include` line (Steam needs it), then `sudo pacman -Syu`.
2. Compare `system/etc/*` with the new machine and apply what still fits:
   - `modprobe.d/nvidia.conf`: NVIDIA power management for sleep.
   - `vconsole.conf`: large console font, needs `terminus-font`. Run `sudo mkinitcpio -P` afterwards.
   - `default/grub`: then `sudo grub-mkconfig -o /boot/grub/grub.cfg`.
   - `locale.conf`; also enable `en_US.UTF-8` in `/etc/locale.gen` and run `sudo locale-gen`.
   - `systemd/system/ollama.service*`: only after installing Ollama (step 5).

## 2. Packages

Clone this repo to `~/personal/code/linux/myconfigs`, then from inside it:

```sh
sudo pacman -S --needed - < packages/pacman.txt
sudo pacman -S --needed --asdeps playerctl xdg-desktop-portal-gtk libnotify
```

`linux`, `amd-ucode` and `nvidia-*` match the old hardware; adjust them if it changed.
If pacman rejects a name, look up what replaced it and carry on without it.

Install `yay` from the AUR by hand, then the rest. `claude-desktop`, `cemu`, `pcsx2`, `haguichi`
and `wechat-bin` are optional apps:

```sh
yay -S --needed - < packages/aur.txt
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
xargs flatpak install flathub < packages/flatpak.txt
```

## 3. Config files

```sh
cp -r home/. ~/        # overwrites; back up existing files first
mkdir -p ~/Pictures/Screenshots
chsh -s /usr/bin/zsh
```

- **tmux plugins:** `git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm`, start tmux, press `prefix` then `I`.
- **Neovim:** has its own repo. Its lock file is ignored there, so the exact plugin versions are kept here:

  ```sh
  git clone https://github.com/kaique-m-oliveira/nvim-config ~/.config/nvim
  cp packages/nvim-pack-lock.json ~/.config/nvim/
  nvim    # accept the plugin installs; Mason then installs the language servers
  ```

- **Sway:** monitor names (`eDP-1`, `HDMI-A-1`) are in `~/.config/sway/config`. Check with `swaymsg -t get_outputs`.
- **JuliaMono** (font, not packaged): https://github.com/cormullion/juliamono, into `~/.local/share/fonts`, then `fc-cache`.
- **Mouse:** Logitech G703 in Solaar, 2550 DPI, onboard profiles off.
- **Git:** `git config --global user.name kaique-m-oliveira`; ask the user for the email.

## 4. Services and groups

```sh
sudo systemctl enable --now NetworkManager bluetooth docker systemd-timesyncd
sudo usermod -aG docker typhon    # log out and in again
```

PipeWire starts by itself. The drawing tablet needs `systemctl --user enable --now opentabletdriver`.

## 5. Installed outside pacman

Use each vendor's current official installer:

| Tool | Notes |
|---|---|
| Claude Code | `curl -fsSL https://claude.ai/install.sh \| bash` |
| ChatGPT desktop (`chatgpt-bin`) | OpenAI's Arch installer; it adds its own pacman repository and signing key |
| Codex, opencode, herdr, Antigravity and its CLI (`agy`) | herdr adds its own hooks to Claude, Codex and opencode. Until it is installed, remove `"plugins": ["./herdr-opencode"]` from `~/.config/opencode/cli.json` |
| Ollama | Binary in `/usr/local/bin`, service in `system/`. Models: `packages/ollama.txt`. It listens on every network interface (`0.0.0.0`), so check the firewall |
| opencode sandbox | `~/.config/opencode-sandbox/build_docker.sh` builds the Docker image |
| Miniconda | In `~/miniconda3`. Recreate an environment with `conda env create -f packages/conda/NAME.yml`. Packages compiled from a project's own source (Gaussian splatting) fail there; install those from the project |
| MATLAB, Flutter, Android SDK, Julia (`juliaup`), COLMAP | Only if needed. `.zshrc` expects `~/matlab`, `~/development/flutter` and `~/Android/Sdk` |

## 6. What the user must restore

Not in this repo on purpose. Ask for these, and never print or commit them:

- SSH key (`~/.ssh`), or create a new one and add it to GitHub and the servers.
- University SSH tunnels (`dante`, `europa`, `titan`): the user name and address of each. Fill in
  `templates/NAME-ssh.service`, save it as `~/.config/systemd/user/<name>-ssh.service`, then
  `systemctl --user enable --now <name>-ssh`. They need the SSH key to work without a password.
- aerc account (`~/.config/aerc/accounts.conf`) and its token, VPN settings (`/etc/openfortivpn/config`), Wi-Fi passwords.
- Sign-ins: Firefox (Sync), Bitwarden, Claude, ChatGPT, Discord, Steam, Spotify.
- Personal files and projects. This repo holds configuration only.

## 7. Check the result

- `./update.sh` followed by `git diff` shows every way the machine still differs from this repo. Do not commit that diff.
- `sway -C` reports no config errors, and `zsh -i -c exit` prints none.
- `Super+Enter` opens WezTerm, `Super+D` the launcher, `Ctrl+Alt+H` the clipboard history with image previews.
- In Firefox, opening a file shows ranger; when saving, `s` saves into the current folder.
- `nvim` opens a Markdown file with an image and shows it.
- `nvidia-smi` works, and so do sound, Bluetooth, brightness and volume keys, and sleep.
