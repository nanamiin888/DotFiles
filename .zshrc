export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
plugins=(git sudo extract history-substring-search command-not-found colored-man-pages zsh-autosuggestions zsh-syntax-highlighting)
source $ZSH/oh-my-zsh.sh
#fpath+=("$HOME/.zsh/pure")
#autoload -U promptinit; promptinit
#prompt pure
#zstyle :prompt:pure:path color 'bold'
#prompt_newline='%666v'
#PROMPT=" $PROMPT"
PROMPT='%F{blue}%n@%m%f %F{magenta}%~%f %# '
# PATH
typeset -U path
path=("$HOME/.cargo/bin" "$HOME/.local/bin" "$HOME/bin" $path)

export EDITOR=nvim
export VISUAL=nvim
#export STARSHIP_CONFIG=~/.cache/wal/starship.toml
bindkey -e

# History
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt APPEND_HISTORY SHARE_HISTORY HIST_IGNORE_DUPS

# Yazi
function y() {
    local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    command yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
    command rm -f -- "$tmp"
}

# Tools (after OMZ and bindkey)
#eval "$(starship init zsh)"
eval "$(zoxide init zsh)"
source <(fzf --zsh)

# Aliases
alias wt="curl 'wttr.in?0Q'"
alias ff='fastfetch'
alias dnfi='sudo dnf in'
alias dnfr='sudo dnf rm'
alias upd='sudo dnf up --refresh'
alias updf='flatpak update'
alias ls='eza --color=auto --icons=auto -a'
alias eza='eza --color=auto --icons=auto -a'
alias ll='eza -l'
alias la='eza -lah'
alias lt='eza -T'
alias v='nvim'
ff
