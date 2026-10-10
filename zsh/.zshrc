typeset -U PATH path  # drop duplicate PATH entries

# --- PATH ---
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
export PATH="/opt/homebrew/opt/python@3.12/libexec/bin:$PATH"
export PATH="$PATH:$HOME/.local/bin"   # claude, cursor-agent
command -v go >/dev/null && export PATH="$PATH:$(go env GOPATH)/bin"

# --- Java ---
# Homebrew OpenJDK (needed by brew's javacc for CPS710)
export JAVA_HOME="/opt/homebrew/opt/openjdk"

# --- Editor ---
export EDITOR="nvim"
export VISUAL="nvim"
alias v="nvim"
alias vi="nvim"
alias vim="nvim"

# --- Tools ---
command -v fzf >/dev/null && source <(fzf --zsh)
if command -v eza >/dev/null; then
  alias ls="eza --icons --group-directories-first"
  alias ll="eza -la --icons --group-directories-first --git"
  alias lt="eza --tree --level=2 --icons --group-directories-first"
fi
command -v bat >/dev/null && alias cat="bat --paging=never --style=plain"
alias lg="lazygit"
alias dot="cd ~/dotfiles"

# Machine-specific or secret stuff (not committed)
[ -f ~/.zshrc.local ] && source ~/.zshrc.local
