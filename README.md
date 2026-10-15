# dotfiles

My macOS setup: WezTerm, zsh + starship, Neovim and Claude Code.

```sh
git clone git@github.com:Kiizon/dotfiles.git ~/dotfiles && ~/dotfiles/install.sh
```

Installs the Brewfile and symlinks each config into place (an existing file is kept as `.bak`).
Add `--policy` to also install the machine-wide Claude Code policy (needs sudo).

| Folder | Linked to |
|---|---|
| `zsh/` | `~/.zshrc`, `~/.zprofile` |
| `starship/` | `~/.config/starship.toml` |
| `wezterm/` | `~/.config/wezterm/wezterm.lua` |
| `nvim/` | `~/.config/nvim` |
| `vim/`, `git/` | `~/.vimrc`, `~/.gitconfig` |
| `claude/` | `~/.claude/settings.json`, `~/.claude/CLAUDE.md` |

## Shell

| Key | Does |
|---|---|
| `→` / `Ctrl F` | Accept the grey suggestion |
| `Ctrl R` | Search command history |
| `gs` `add` `push` `pull` | git status / add . / push / pull |
| `lg` | lazygit |
| `dot` | cd ~/dotfiles |

## WezTerm

| Key | Does |
|---|---|
| `Cmd T` / `Cmd 1-9` | New tab / switch tab |
| `Cmd D` / `Cmd Shift D` | Split side by side / top and bottom |
| `Cmd [` / `Cmd ]` | Previous / next pane |
| `Cmd W` | Close pane |

## Neovim

Leader is Space; press it and wait to see every key.

| Key | Does |
|---|---|
| `Space e` | File tree |
| `Space f` / `Space s` | Find file / search text |
| `Space b` | Open buffers |
| `Space w` | Save |
| `gd` / `K` | Go to definition / docs |
