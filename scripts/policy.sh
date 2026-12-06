#!/usr/bin/env bash
# Apply schedule + retention + ignore rules (server must be running).
source "$(dirname "$0")/common.sh"
"${KOPIA_EXEC[@]}" policy set --global \
  --compression=zstd \
  --keep-latest="$KEEP_LATEST" --keep-daily="$KEEP_DAILY" \
  --keep-weekly="$KEEP_WEEKLY" --keep-monthly="$KEEP_MONTHLY" --keep-annual="$KEEP_ANNUAL"
for src in /data/home /data/docker-volumes /data/dumps; do
  "${KOPIA_EXEC[@]}" policy set "$src" --snapshot-time="$SNAPSHOT_TIME"
done
"${KOPIA_EXEC[@]}" policy set /data/home \
  --add-ignore=node_modules --add-ignore=.cache --add-ignore=vendor
"${KOPIA_EXEC[@]}" policy show --global
