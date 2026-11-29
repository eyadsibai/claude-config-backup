#!/usr/bin/env bash
set -euo pipefail

src=$(cd "$(dirname "$0")" && pwd)
dst="${HOME}/.local/bin"

mkdir -p "$dst"
ln -sfn "$src/.local/bin/backup-claude-config" "$dst/backup-claude-config"
echo "Linked backup-claude-config -> $dst/backup-claude-config"
