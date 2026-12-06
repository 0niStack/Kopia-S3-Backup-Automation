#!/usr/bin/env bash
# Manual snapshot of all three sources (dump first so DB data is consistent).
source "$(dirname "$0")/common.sh"
"$ROOT/scripts/mysql-dump.sh" || echo "WARN: mysql dump skipped/failed"
for src in /data/home /data/docker-volumes /data/dumps; do
  "${KOPIA_EXEC[@]}" snapshot create "$src"
done
