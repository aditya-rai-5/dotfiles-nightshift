# ┌────────────────────────────────────────────────────────────┐
# │ NIGHTSHIFT zsh — no framework, starts in ~50 ms             │
# │ Machine-only additions: ~/.zshrc.local (not in git)         │
# └────────────────────────────────────────────────────────────┘

# ── PATH (carried over from ~/.bashrc) ───────────────────────
typeset -U path PATH
path=("$HOME/.local/bin" "$HOME/.npm-global/bin" "$HOME/go/bin" "$HOME/.cargo/bin" $path)
export PATH

export EDITOR=nvim VISUAL=nvim BROWSER=firefox PAGER=less LESS='-R -F -i'
export MANPAGER="sh -c 'col -bx | bat -l man -p'" MANROFFOPT="-c"
export GOPATH="$HOME/go"

[[ -o interactive ]] || return

# ── history ──────────────────────────────────────────────────
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt EXTENDED_HISTORY SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS HIST_VERIFY

# ── options ──────────────────────────────────────────────────
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT INTERACTIVE_COMMENTS EXTENDED_GLOB NO_BEEP
bindkey -e                                   # emacs keys (Ctrl+A/E, Alt+B/F...)
bindkey '^[[1;5C' forward-word               # Ctrl+Right
bindkey '^[[1;5D' backward-word              # Ctrl+Left
bindkey '^[[H' beginning-of-line '^[[F' end-of-line '^[[3~' delete-char
autoload -U up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search; zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search   # ↑ searches history by what you typed
bindkey '^[[B' down-line-or-beginning-search

# ── completion (cache rebuilt at most once a day) ────────────
autoload -Uz compinit
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) ]]; then compinit; else compinit -C; fi
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:descriptions' format '%F{#a855f7}-- %d --%f'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"

# ── tools (each only if installed) ───────────────────────────
have() { (( $+commands[$1] )); }
have fzf      && source <(fzf --zsh)
have zoxide   && eval "$(zoxide init zsh)"
have starship && eval "$(starship init zsh)"

export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
export FZF_DEFAULT_OPTS="--height 40% --layout reverse --border rounded --info inline \
 --color=bg+:#151b29,bg:-1,fg:#d8dee9,fg+:#ffffff,hl:#a855f7,hl+:#c084fc \
 --color=border:#6d28d9,prompt:#39ff14,pointer:#00e5ff,marker:#39ff14,spinner:#a855f7,info:#8491a5,header:#00e5ff \
 --prompt '❯ ' --pointer '▌' --marker '+'"
export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always --line-range :200 {}'"
export BAT_THEME="ansi"

# ── aliases ──────────────────────────────────────────────────
if have eza; then
    alias ls='eza --group-directories-first --icons=auto'
    alias ll='eza -lah --group-directories-first --icons=auto --git'
    alias la='eza -a --group-directories-first --icons=auto'
    alias lt='eza --tree --level=2 --icons=auto --git-ignore'
else
    alias ll='ls -lah --color=auto'
fi
have bat && alias cat='bat -pp'
alias v='nvim' vim='nvim'
alias t='tmux' ta='tmux attach || tmux new -s main'
alias lg='lazygit' lzd='lazydocker'
alias update='sudo pacman -Syu'
alias grep='grep --color=auto' ip='ip -color=auto'
alias ..='cd ..' ...='cd ../..'
alias reload='exec zsh'

# git
alias g='git'
alias gs='git status -sb'
alias ga='git add' gaa='git add -A' gap='git add -p'
alias gc='git commit' gca='git commit --amend' gcm='git commit -m'
alias gco='git checkout' gsw='git switch' gswc='git switch -c'
alias gb='git branch -vv' gbd='git branch -d'
alias gd='git diff' gds='git diff --staged'
alias gdiff='git -c core.pager=delta -c delta.navigate=true -c delta.dark=true diff'
alias gl='git log --graph --pretty=format:"%C(magenta)%h%C(reset) %C(cyan)%ad%C(reset) %s%C(green)%d%C(reset) %C(dim)%an" --date=short -n 30'
alias gp='git push' gpf='git push --force-with-lease' gpl='git pull --rebase'
alias gf='git fetch --all --prune'
alias grb='git rebase' grbi='git rebase -i' grbc='git rebase --continue' grba='git rebase --abort'
alias gst='git stash' gstp='git stash pop'
# OSS: keep a fork in sync with upstream
alias gsync='git fetch upstream && git rebase upstream/$(git symbolic-ref refs/remotes/upstream/HEAD --short 2>/dev/null | cut -d/ -f2 || echo main)'

# containers / k8s
alias d='docker' dc='docker compose' dps='docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"'
alias k='kubectl'

# ── functions ────────────────────────────────────────────────
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }

# tm [name]: attach to / create a tmux session named after the current directory
tm() {
    local name="${1:-${PWD##*/}}"; name="${name//./_}"
    if [[ -n $TMUX ]]; then tmux has -t "=$name" 2>/dev/null || tmux new -ds "$name" -c "$PWD"; tmux switch-client -t "=$name"
    else tmux new -A -s "$name" -c "$PWD"; fi
}

# p: fuzzy-jump into a project under ~/Project and open a tmux session there
p() {
    local dir; dir=$(fd -t d -d 1 . "$HOME/Project" 2>/dev/null | fzf --prompt 'project ❯ ') || return
    cd "$dir" && tm
}

# clone-fork owner/repo: clone your fork, add the original as "upstream"  (needs `gh auth login`)
clone-fork() { gh repo fork "$1" --clone --remote && cd "${1##*/}"; }

# ── plugins: load last (syntax highlighting must be the very last) ──
[[ -r /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && {
    source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
    ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#4b5568'
    ZSH_AUTOSUGGEST_STRATEGY=(history completion)
}
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
[[ -r /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && {
    source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
    ZSH_HIGHLIGHT_STYLES[command]='fg=#39ff14'
    ZSH_HIGHLIGHT_STYLES[builtin]='fg=#39ff14'
    ZSH_HIGHLIGHT_STYLES[alias]='fg=#39ff14'
    ZSH_HIGHLIGHT_STYLES[function]='fg=#39ff14'
    ZSH_HIGHLIGHT_STYLES[precommand]='fg=#39ff14,underline'
    ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#ff4d6d'
    ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#a855f7'
    ZSH_HIGHLIGHT_STYLES[path]='fg=#00e5ff,underline'
    ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#facc15'
    ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#facc15'
    ZSH_HIGHLIGHT_STYLES[comment]='fg=#8491a5'
}
