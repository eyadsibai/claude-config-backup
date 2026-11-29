#!/usr/bin/env bash
set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd)
bin="$repo/.local/bin/backup-claude-config"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

export HOME="$tmp/home"
mkdir -p "$HOME/.claude/skills" "$HOME/.claude/projects/demo/memory" "$HOME/.claude/plugins/cache/huge" "$HOME/custom-skill"
echo "# Rules" >"$HOME/.claude/CLAUDE.md"
echo '{"secret":"token"}' >"$HOME/.claude/.credentials.json"
echo "remember this" >"$HOME/.claude/projects/demo/memory/MEMORY.md"
echo "skip transcript" >"$HOME/.claude/projects/demo/session.jsonl"
echo "cached repo" >"$HOME/.claude/plugins/cache/huge/blob"
echo "skill body" >"$HOME/custom-skill/SKILL.md"
ln -s "$HOME/custom-skill" "$HOME/.claude/skills/custom"

cat >"$HOME/.claude.json" <<'JSON'
{
  "mcpServers": {"demo": {"command": " demo"}},
  "machineId": "strip-me",
  "oauthAccount": {"email": "me@example.com"},
  "numStartups": 999,
  "projects": {
    "/work/demo": {
      "hasTrustDialogAccepted": true,
      "lastCost": 12.34
    }
  }
}
JSON

dest="$tmp/backups"
"$bin" --dest "$dest" --keep 2 >/dev/null

archive=$(find "$dest" -name 'claude-config-*.tar.zst' | head -1)
[[ -f $archive ]] || { echo "archive not created" >&2; exit 1; }

unpack="$tmp/unpack"
mkdir -p "$unpack"
tar --zstd -xf "$archive" -C "$unpack"
root=$(find "$unpack" -mindepth 1 -maxdepth 1 -type d | head -1)

[[ -f $root/MANIFEST.txt ]]
[[ -f $root/RESTORE.md ]]
[[ -f $root/SYMLINKS.txt ]]
[[ -f $root/files/.claude/CLAUDE.md ]]
[[ -f $root/files/.claude/projects/demo/memory/MEMORY.md ]]
[[ -f $root/files/custom-skill/SKILL.md ]]
[[ ! -e $root/files/.claude/.credentials.json ]]
[[ ! -e $root/files/.claude/projects/demo/session.jsonl ]]
[[ ! -e $root/files/.claude/plugins/cache ]]

jq -e '.mcpServers.demo and (.machineId == null) and (.oauthAccount == null) and (.projects["/work/demo"].lastCost == null) and .projects["/work/demo"].hasTrustDialogAccepted' \
  "$root/files/.claude.json" >/dev/null

echo "backup-claude-config test passed"
