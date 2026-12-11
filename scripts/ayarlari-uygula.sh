#!/usr/bin/env bash
# Repodaki genel ayarları ~/.claude altına bağlar (symlink).
# Repoyu güncelleyince (git pull) ayarlar da otomatik güncellenir.
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p ~/.claude
ln -sfn "$REPO/ayarlar/settings.json" ~/.claude/settings.json
ln -sfn "$REPO/ayarlar/CLAUDE.md"     ~/.claude/CLAUDE.md
echo "✅ Ayarlar bağlandı: ~/.claude/settings.json, ~/.claude/CLAUDE.md"
