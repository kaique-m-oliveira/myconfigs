## ~/.zshrc
#
# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi


source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh


# Auto complete 
autoload -Uz compinit
compinit
zmodload zsh/complist

autoload -Uz select-word-style
select-word-style bash

zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' menu yes select
zstyle ':completion:*' verbose yes
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}

setopt autocd


# Force emacs keybindings (^E end-of-line, ^P prev-history, ^N next-history).
# Why: zsh defaults to viins when $EDITOR/$VISUAL contains "vi" (matches "nvim"),
# leaving those emacs keys unbound so tty echoctl prints them as ^E/^P/^N.
bindkey -e

bindkey '^I' expand-or-complete #tab autocomplete
bindkey '^[[Z' reverse-menu-complete #shift+tab autocomplete
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word


# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# Aliases
alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ll='ls -lah'
alias l='ls -lh'
alias mv='mv -i'


alias pdfcut="~/.local/bin/zathura_cut.sh"




# Prompt
PS1='[%n@%m %1~]$ '

# fzf
eval "$(fzf --zsh)"


# History
export HISTFILE=~/.zsh_history
export HISTSIZE=100000
export SAVEHIST=200000

export HISTCONTROL=ignoreboth:erasedups

setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_SAVE_NO_DUPS



# History append immediately
# precmd() { history -a }
source /usr/share/zsh-theme-powerlevel10k/powerlevel10k.zsh-theme
source /usr/share/zsh-theme-powerlevel10k/powerlevel10k.zsh-theme

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
__conda_setup="$('/home/typhon/miniconda3/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__conda_setup"
else
    if [ -f "/home/typhon/miniconda3/etc/profile.d/conda.sh" ]; then
        . "/home/typhon/miniconda3/etc/profile.d/conda.sh"
    else
        export PATH="/home/typhon/miniconda3/bin:$PATH"
    fi
fi
unset __conda_setup
# <<< conda initialize <<<

export PYTHON_COLORS=1 
export PATH="$HOME/.local/bin:$PATH"
export OLLAMA_BASE_URL="http://127.0.0.1:11434/v1"

opencode-safe() {
    bash "$HOME/.config/opencode-sandbox/opencode-safe.sh" "$@"
}

# opencode-safe() {
#     local project="$PWD"
#     local base
#     local hash
#     local name
#
#     base="$(basename "$project")"
#     hash="$(printf '%s' "$project" | sha256sum | cut -c1-8)"
#     name="opencode-${base}-${hash}"
#
#     if ! docker container inspect "$name" >/dev/null 2>&1; then
#         docker create -it \
#             --name "$name" \
#             --hostname "opencode-${base}" \
#             --network=host \
#             --init \
#             --shm-size=2g \
#             --workdir "$project" \
#             --mount type=bind,src="$project",dst="$project" \
#             --mount type=bind,src="$HOME/.config/opencode-docker",dst=/home/dev/.config/opencode,readonly \
#             -e TERM=xterm-256color \
#             -e COLORTERM=truecolor \
#             -e LANG=C.UTF-8 \
#             -e LC_ALL=C.UTF-8 \
#             opencode-sandbox 
#     fi
#
#     docker start -ai "$name"
# }
#
# opencode-safe() {
#     local project="$PWD"
#     local base
#     local hash
#     local name
#
#     base="$(basename "$project")"
#     hash="$(printf '%s' "$project" | sha256sum | cut -c1-8)"
#     name="opencode-${base}-${hash}"
#
#     if ! docker container inspect "$name" >/dev/null 2>&1; then
#         docker create -it \
#             --name "$name" \
#             --hostname "opencode-${base}" \
#             --network=host \
#             --init \
#             --shm-size=2g \
#             --workdir "$project" \
#             --mount type=bind,src="$project",dst="$project" \
#             --mount type=bind,src="$HOME/.config/opencode-docker/cli.json",dst=/home/dev/.config/opencode/cli.json,readonly \
#             -e TERM=xterm-256color \
#             -e COLORTERM=truecolor \
#             -e LANG=C.UTF-8 \
#             -e LC_ALL=C.UTF-8 \
#             --entrypoint /bin/bash \
#             opencode-sandbox \
#             -lc '
#                 opencode service set hostname 127.0.0.1 >/dev/null
#                 opencode service set port 4097 >/dev/null
#                 opencode service set password opencode-local >/dev/null
#                 opencode service start >/dev/null
#                 exec opencode --server http://127.0.0.1:4097
#             '
#     fi
#
#     docker start -ai "$name"
# }
#
#             #FIX: this one worked above
#             # --mount type=bind,src="$HOME/.config/opencode-docker",dst=/home/dev/.config/opencode,readonly \

# opencode


export PATH=/home/typhon/.opencode/bin:$PATH
export PATH="$HOME/development/flutter/bin:$PATH"
export ANDROID_HOME="$HOME/Android/Sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"

export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"

export EDITOR="nvim"


# MATLAB R2025b (local install in ~/matlab, headless-capable)
alias matlab="$HOME/matlab/run-matlab.sh"
# mrun /path/to/file.m — run a script with no UI, print results, exit
mrun() { "$HOME/matlab/run-matlab.sh" -batch "run('$1')"; }


# Added by Antigravity CLI installer
export PATH="/home/typhon/.local/bin:$PATH"
