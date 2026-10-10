# dotfiles

My macOS terminal setup: zsh, Neovim, tmux, WezTerm and Claude Code.

## Install

```bash
git clone git@github.com:Kiizon/dotfiles.git ~/dotfiles && ~/dotfiles/install.sh
```

This installs Homebrew packages, links each config into place (old files are saved as `.bak`), and applies the Claude Code security policy. Add `--dry-run` to preview.

## Neovim keys

Leader is Space.

| Key | Action |
|---|---|
| `Space e` | File tree |
| `Space ff` / `Space fg` | Find file / search text |
| `gd` / `K` | Go to definition / docs |
| `Space rn` | Rename |
