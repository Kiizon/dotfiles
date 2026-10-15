typeset -U path  # no duplicate PATH entries

# PATH
path=(
  /opt/homebrew/opt/python@3.12/libexec/bin
  $path
  ~/.local/bin   # claude
  ~/go/bin       # go install
)
export JAVA_HOME=/opt/homebrew/opt/openjdk
export EDITOR=nvim VISUAL=nvim

# Aliases
alias v=nvim vi=nvim vim=nvim
alias ls="eza --icons --group-directories-first"
alias ll="eza -la --icons --group-directories-first --git"
alias lt="eza --tree --level=2 --icons --group-directories-first"
alias cat="bat --paging=never --style=plain"
alias lg=lazygit
alias dot="cd ~/dotfiles"
alias ..="cd .."
alias gs="git status" add="git add ." push="git push" pull="git pull"

# Prompt, fuzzy history (Ctrl+R), grey suggestions (→ or Ctrl+F to accept), command colouring
BREW=/opt/homebrew/share
eval "$(starship init zsh)"
source <(fzf --zsh)
source $BREW/zsh-autosuggestions/zsh-autosuggestions.zsh
bindkey '^f' autosuggest-accept
source $BREW/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh  # must be last

# Machine-specific settings and secrets (not committed)
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
