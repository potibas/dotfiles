# Prevent > from overwriting existing files; use >| to overwrite intentionally.
set -o noclobber

# Omarchy environment (OMARCHY_PATH + PATH), needed even for non-interactive shells
[[ -r /usr/share/omarchy/default/bash/env-bootstrap ]] && source /usr/share/omarchy/default/bash/env-bootstrap

# Stop uv's (cargo-dist) installer from editing shell rc files
export UV_NO_MODIFY_PATH=1

# If not running interactively, don't do anything else (leave this above the rc source)
[[ $- != *i* ]] && return

# All the default Omarchy aliases and functions
# (don't mess with these directly, just overwrite them here!)
source "$OMARCHY_PATH/default/bash/rc"

## Keep unlimited history in memory and in ~/.bash_history.
HISTSIZE=-1
HISTFILESIZE=-1

## Saves to history immediately after every command, no overwrites
shopt -s histappend
PROMPT_COMMAND="history -a; history -n; $PROMPT_COMMAND"

# Composer
export PATH="$PATH:$HOME/.config/composer/vendor/bin"

## Aliases
alias d="docker"
alias dust="dust --apparent-size"
alias d1="dust -d 1"
alias gpg="gpg -z0"
alias ls='eza -lbh --group-directories-first --icons=auto'
alias ll="ls -la"
alias v="nvim"
alias vi="nvim"
alias y="yadm"
alias yg='lazygit --git-dir="$HOME/.local/share/yadm/repo.git" --work-tree="$HOME"'
alias ys='yadm enter bash -i'

## Opens Claude inside work dir (unalias first: Omarchy defines `c` as an alias)
unalias c 2>/dev/null
c() { cd ~/Work && claude "$@"; }

# gpg
export GPG_TTY=$(tty)

## Opens Neovim inside yadm
yv() {
  yadm enter nvim "$@"
}

## Opens lazygit but refuses if inside merge/cherry-pick/rebase/revert
lazygit() {
  local s
  for s in MERGE_HEAD rebase-merge rebase-apply CHERRY_PICK_HEAD REVERT_HEAD; do
    if [[ -e "$(git rev-parse --git-path "$s" 2>/dev/null)" ]]; then
      echo "lazygit: not opening, operation in progress ($s). See: git status" >&2
      return 1
    fi
  done
  PATH="$HOME/.local/lib/lazygit-guard:$PATH" command lazygit "$@"
}

## Opens gitg detached from the command-line
gg() {
  setsid -f gitg "${@:-.}" >/dev/null 2>&1;
}

## makes a new directory and directly chdirs into it
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }

## Laravel sail
alias sail='sh $([ -f sail ] && echo sail || echo vendor/bin/sail)'

# Temporary aliases until I get used to the new ones
alias pbcopy="wl-copy"
alias pbpaste="wl-paste"
