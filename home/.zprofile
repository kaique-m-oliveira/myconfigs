# ~/.zprofile

[[ -f ~/.zshrc ]] && source ~/.zshrc

export MOZ_ENABLE_WAYLAND=1

# GTK >= 4.20 no longer handles dead keys / compose sequences itself on
# Wayland without an IME. No IME runs here, so force GTK's built-in simple
# input method (restores ó/â/etc. in Ghostty, Firefox, all GTK apps).
# NOTE: keep exports above the `exec sway` below - exec replaces this shell,
# so anything after it never runs on the tty1 auto-login path.
export GTK_IM_MODULE=simple

if [ -z "$WAYLAND_DISPLAY" ] && [ -n "$XDG_VTNR" ] && [ "$XDG_VTNR" -eq 1 ]; then 
	exec sway --unsupported-gpu
fi


# Added by Antigravity CLI installer
export PATH="/home/typhon/.local/bin:$PATH"
