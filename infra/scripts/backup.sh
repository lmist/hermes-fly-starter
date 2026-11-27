#!/usr/bin/env bash
# Refresh seed/ from the live machine. Skips secrets (.env, auth.json), sessions/state.db, and git-cloned skills (seed/skills.git).
# Usage: backup.sh [fly-app]
set -euo pipefail
APP="${1:-hermes-agent}"; DIR="$(cd "$(dirname "$0")/.." && pwd)/seed"
for f in SOUL.md config.yaml; do
  fly ssh console -a "$APP" -C "cat /opt/data/$f" | grep -v '^Connecting' > "$DIR/$f.tmp" && mv "$DIR/$f.tmp" "$DIR/$f"
done
paths="memories/MEMORY.md memories/USER.md $(grep -vE '^\s*(#|$)' "$DIR/skills.local" | sed 's#^#skills/#' | tr '\n' ' ')"
fly ssh console -a "$APP" -C "sh -c 'cd /opt/data && tar czf /tmp/seed.tgz $paths'" >/dev/null
fly ssh sftp get /tmp/seed.tgz /tmp/seed.tgz -a "$APP" >/dev/null
fly ssh console -a "$APP" -C "rm -f /tmp/seed.tgz" >/dev/null
tar xzf /tmp/seed.tgz -C "$DIR" && rm /tmp/seed.tgz
echo "backed up to $DIR"
