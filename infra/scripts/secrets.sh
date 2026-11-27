#!/usr/bin/env bash
# Push secrets to the Fly app. Values never touch Terraform state or this repo.
# Reads exported env vars first, then ENV_FILE (default: infra/.env, gitignored).
# Usage: secrets.sh <fly-app>
set -euo pipefail
APP="$1"; ENV_FILE="${ENV_FILE:-$(cd "$(dirname "$0")/.." && pwd)/.env}"
val() { [ -f "$ENV_FILE" ] && grep -E "^$1=" "$ENV_FILE" | head -1 | cut -d= -f2- | tr -d "\"'" || true; }
args=()
for k in OPENAI_API_KEY DISCORD_BOT_TOKEN SLACK_BOT_TOKEN TELEGRAM_BOT_TOKEN; do
  v="${!k:-$(val "$k")}"; [ -n "$v" ] && args+=("$k=$v")
done
[ ${#args[@]} -eq 0 ] && { echo "no secrets found (set OPENAI_API_KEY at minimum)" >&2; exit 1; }
printf '%s\n' "${args[@]}" | fly secrets import --stage -a "$APP"
