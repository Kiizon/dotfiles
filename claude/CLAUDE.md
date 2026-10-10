# Global instructions

## Environment
- macOS (Apple Silicon), zsh, Homebrew at /opt/homebrew.
- Editor is Neovim. Terminal is WezTerm.
- Prefer `rg` over grep and `fd` over find; both are installed.
- Dotfiles live in ~/dotfiles and are symlinked into place. Edit the copy in ~/dotfiles, not the symlink target.

## Working style
- Don't add Co-Authored-By or "Generated with Claude" lines to commits or PRs.
- Ask before installing packages or pushing to a remote.
- Never read or print secrets (.env files, ~/.ssh, cloud credentials).
