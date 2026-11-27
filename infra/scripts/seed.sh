#!/usr/bin/env bash
# Push agent state from seed/ onto the Hermes data volume, then restart.
#   SOUL.md, config.yaml      overwritten
#   memories/, skills/        merged, never clobbering files already on the box
#   skills.git                cloned if missing
# Usage: seed.sh <fly-app>
set -euo pipefail
APP="$1"; DIR="$(cd "$(dirname "$0")/.." && pwd)/seed"
sh() { fly ssh console -a "$APP" -C "$1"; }
for i in $(seq 1 30); do fly ssh console -a "$APP" -C "true" >/dev/null 2>&1 && break; sleep 5; done

# gzip: config.yaml is too big for one argv otherwise
for f in SOUL.md config.yaml; do
  b=$(gzip -9c < "$DIR/$f" | base64 | tr -d '\n')
  sh "sh -c 'echo $b | base64 -d | gunzip > /opt/data/$f && chown 10000:10000 /opt/data/$f'"
done

b=$(tar czf - -C "$DIR" memories skills | base64 | tr -d '\n')
sh "sh -c 'cd /opt/data && echo $b | base64 -d | tar xzkf - 2>/dev/null; chown -R 10000:10000 memories skills'"

{ grep -vE '^\s*(#|$)' "$DIR/skills.git" || true; } | while read -r name repo commit; do
  sh "sh -c 'cd /opt/data/skills && [ -d $name ] || (git clone -q $repo $name && git -C $name checkout -q $commit && chown -R 10000:10000 $name)'"
done

fly machine list -a "$APP" -q | tr -d ' ' | xargs -I{} fly machine update {} -a "$APP" --yes  # update (not restart): applies staged secrets and reloads seeded files
