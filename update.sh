#!/bin/bash
# Bring this repo up to date with this machine: copies the current version of
# every tracked config and regenerates the package lists. Review with
# `git diff`, then commit. New config files must be added by hand once.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

copy() { # <source> <file in repo>
    if [ -e "$1" ]; then cp -P --preserve=mode "$1" "$2"; else echo "missing: $1" >&2; fi
}
git ls-files home | while read -r f; do copy ~/"${f#home/}" "$f"; done
git ls-files system | while read -r f; do copy "/${f#system/}" "$f"; done

# chatgpt-bin comes from OpenAI's own repository, embree3 is gone from the AUR.
pacman -Qqen | grep -vx chatgpt-bin > packages/pacman.txt
pacman -Qqem | grep -vx embree3 > packages/aur.txt
flatpak list --app --columns=application > packages/flatpak.txt
if command -v ollama > /dev/null; then
    models=$(ollama list 2> /dev/null | awk 'NR > 1 { print $1 }') || models=
    [ -z "$models" ] || echo "$models" > packages/ollama.txt
fi
[ ! -f ~/.config/nvim/nvim-pack-lock.json ] || cp ~/.config/nvim/nvim-pack-lock.json packages/

conda=~/miniconda3/bin/conda
if [ -x "$conda" ]; then
    for env in ~/miniconda3/envs/*/; do
        name=$(basename "$env")
        "$conda" env export -n "$name" --no-builds 2> /dev/null | grep -v '^prefix:' \
            > "packages/conda/$name.yml.tmp" && mv "packages/conda/$name.yml.tmp" "packages/conda/$name.yml" &
    done
    wait
fi
git status --short
