#!/usr/bin/env bash
# Merge claude/security-policy.json into ~/.claude/settings.json.
#   --dry-run   show the diff, change nothing
#
# Deny/allow lists are combined (nothing already there is removed), other keys
# from the policy win. Also cleans up keys the docs mark as deprecated or invalid.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
POLICY="$DOTFILES/claude/security-policy.json"
TARGET="$HOME/.claude/settings.json"
DRY=0
[[ "${1:-}" == "--dry-run" ]] && DRY=1

command -v jq >/dev/null || { echo "jq is required: brew install jq"; exit 1; }
SRC="$TARGET"
if [[ ! -e "$SRC" ]]; then
  SRC="$(mktemp)"; echo '{}' > "$SRC"
  mkdir -p "$(dirname "$TARGET")"
fi

merged="$(jq -s '
  def union(a; b): (a // []) + ((b // []) - (a // []));
  .[0] as $s | .[1] as $p
  | ($s * $p)
  | .permissions.deny = union($s.permissions.deny; $p.permissions.deny)
  | .sandbox.filesystem.denyRead  = union($s.sandbox.filesystem.denyRead;  $p.sandbox.filesystem.denyRead)
  | .sandbox.filesystem.allowRead = union($s.sandbox.filesystem.allowRead; $p.sandbox.filesystem.allowRead)
  | .sandbox.filesystem.denyWrite = union($s.sandbox.filesystem.denyWrite; $p.sandbox.filesystem.denyWrite)
  # ":*" only works at the end of a Bash rule, so these never matched
  | .permissions.deny -= ["Bash(curl:* | sh)", "Bash(curl:* | bash)"]
  # gitAttribution is not a Claude Code setting; includeCoAuthoredBy is deprecated
  | if has("includeCoAuthoredBy") and .includeCoAuthoredBy == false then .attribution = false else . end
  | del(.gitAttribution, .includeCoAuthoredBy)
' "$SRC" "$POLICY")"

if (( DRY )); then
  diff -u "$SRC" <(printf '%s\n' "$merged") && echo "No changes."
  exit 0
fi

backup="(none, file was new)"
if [[ -e "$TARGET" ]]; then
  backup="$TARGET.pre-policy.bak.$(date +%Y%m%d-%H%M%S)"
  cp "$TARGET" "$backup"
fi
# Write through the symlink so it keeps pointing at the dotfiles repo
printf '%s\n' "$merged" > "$TARGET"
echo "Applied $POLICY"
echo "  -> $TARGET$( [[ -L $TARGET ]] && echo " (-> $(readlink "$TARGET"))")"
echo "  backup: $backup"
