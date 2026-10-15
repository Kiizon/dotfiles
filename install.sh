#!/usr/bin/env bash
# One-command setup: ~/dotfiles/install.sh
#   --no-brew   skip Homebrew packages
#   --policy    also install the machine-wide Claude Code managed policy (needs sudo)
#   --dry-run   print what would happen, change nothing
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
DO_BREW=1 DO_POLICY=0 DRY=0

for arg in "$@"; do
  case "$arg" in
    --no-brew) DO_BREW=0 ;;
    --policy)  DO_POLICY=1 ;;
    --dry-run) DRY=1 ;;
    *) echo "unknown flag: $arg"; exit 1 ;;
  esac
done

say() { printf '\033[1;35m==>\033[0m %s\n' "$*"; }
run() { if (( DRY )); then echo "  [dry-run] $*"; else "$@"; fi; }

# Symlink $DOTFILES/$1 -> $2. A real file or directory already there is
# moved to $2.bak.<timestamp> first; an old symlink is just replaced.
link() {
  local src="$DOTFILES/$1" dst="$2"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    echo "  ok      $dst"; return
  fi
  if [[ -e "$dst" && ! -L "$dst" ]]; then
    run mv "$dst" "$dst.bak.$STAMP"
    echo "  backup  $dst -> $dst.bak.$STAMP"
  fi
  run mkdir -p "$(dirname "$dst")"
  run ln -sfn "$src" "$dst"
  echo "  link    $dst"
}

# 1. Xcode command line tools + Homebrew
if (( DO_BREW )); then
  if ! xcode-select -p >/dev/null 2>&1; then
    say "Installing Xcode command line tools (rerun this script after it finishes)"
    run xcode-select --install; exit 0
  fi
  if ! command -v brew >/dev/null; then
    say "Installing Homebrew"
    run /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
  say "Installing Brewfile packages"
  # Don't abort if one cask fails (e.g. an app already installed outside brew)
  run brew bundle --file="$DOTFILES/Brewfile" || say "Some Brewfile entries failed; see above"
fi

# 2. Symlink configs
say "Linking dotfiles"
link zsh/.zshrc              "$HOME/.zshrc"
link zsh/.zprofile           "$HOME/.zprofile"
link vim/.vimrc              "$HOME/.vimrc"
link git/.gitconfig          "$HOME/.gitconfig"
link nvim                    "$HOME/.config/nvim"
link wezterm/wezterm.lua     "$HOME/.config/wezterm/wezterm.lua"
link starship/starship.toml  "$HOME/.config/starship.toml"

# 3. Claude Code
say "Setting up Claude Code"
if ! command -v claude >/dev/null; then
  run bash -c "curl -fsSL https://claude.ai/install.sh | bash"
fi
link claude/settings.json    "$HOME/.claude/settings.json"
link claude/CLAUDE.md        "$HOME/.claude/CLAUDE.md"
say "Applying Claude security policy"
if (( DRY )); then
  "$DOTFILES/claude/apply-policy.sh" --dry-run
else
  "$DOTFILES/claude/apply-policy.sh"
fi
if [[ ! -d "$HOME/.claude/skills/humanizer" ]]; then
  run git clone --quiet git@github.com:blader/humanizer.git "$HOME/.claude/skills/humanizer" \
    || say "Couldn't clone humanizer skill (no GitHub SSH key yet?)"
fi

if (( DO_POLICY )); then
  POLICY_DIR="/Library/Application Support/ClaudeCode"
  say "Installing managed policy to $POLICY_DIR (sudo)"
  run sudo mkdir -p "$POLICY_DIR"
  run sudo cp "$DOTFILES/claude/managed-settings.json" "$POLICY_DIR/managed-settings.json"
fi

# 4. Neovim plugins (headless, so first launch is instant)
if command -v nvim >/dev/null && (( ! DRY )); then
  say "Installing Neovim plugins"
  nvim --headless "+Lazy! sync" +qa >/dev/null 2>&1 || say "Lazy sync had errors; open nvim to see them"
fi

say "Done. Restart your terminal or run: exec zsh"
exit 0
