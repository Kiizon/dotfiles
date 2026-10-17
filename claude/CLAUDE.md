# Global instructions

## Environment
- macOS (Apple Silicon), zsh, Homebrew at /opt/homebrew.
- Editor is Neovim. Terminal is WezTerm.
- Prefer `rg` over grep and `fd` over find; both are installed.
- Dotfiles live in ~/dotfiles and are symlinked into place. Edit the copy in ~/dotfiles, not the symlink target.

## Working style
- Don't add Co-Authored-By or "Generated with Claude" lines to commits or PRs.
- Ask before installing packages or pushing to a remote, unless the project's CLAUDE.md allows it.
- Never read or print secrets (.env files, ~/.ssh, cloud credentials).

## Headless Chrome in the Bash sandbox
- Use Playwright's Chromium (`~/Library/Caches/ms-playwright/`), not /Applications/Google Chrome.app, which can't start sandboxed.
- Always pass `--single-process`: multi-process Chromium needs to register a Mach service, which the sandbox blocks.
- For localhost dev servers also pass `--no-proxy-server`. Bind servers to 127.0.0.1.
- Quick look: `chrome-headless-shell --single-process --no-proxy-server --screenshot="$TMPDIR/shot.png" --window-size=1280,800 <url>`, then Read the PNG.
- Playwright: `chromium.launch({ args: ['--single-process', '--no-proxy-server'] })`.
