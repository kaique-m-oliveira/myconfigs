#!/bin/sh
# File picker for apps. Opening files and folders uses the stock ranger wrapper.
# Saving opens ranger in the start folder, where `s` saves into the folder you
# are in (see "Saving from apps" in ~/.config/ranger/commands.py).
if [ "$3" != 1 ]; then
    exec /usr/share/xdg-desktop-portal-termfilechooser/ranger-wrapper.sh "$@"
fi

# The portal passes ' as '\'' in the path.
path=$(printf %s "$4" | sed "s/'\\\\''/'/g")
out=$5
shift 6 # what remains is TERMCMD

exec "$@" env RANGER_SAVE_OUT="$out" RANGER_SAVE_NAME="${path##*/}" \
    ranger --cmd=save_start "${path%/*}/"
