#!/usr/bin/env bash
# Restore the latest /data/dumps snapshot into ./restore and spot-verify the repo.
source "$(dirname "$0")/common.sh"
ID=$("${KOPIA_EXEC[@]}" snapshot list /data/dumps --json | python3 -c \
  'import sys,json; s=json.load(sys.stdin); print(s[-1]["rootEntry"]["obj"])')
echo "Latest snapshot root object: $ID"
rm -rf "$RESTORE_DIR"/latest-dumps
"${KOPIA_EXEC[@]}" snapshot restore "$ID" /restore/latest-dumps
ls -lah "$RESTORE_DIR"/latest-dumps
"${KOPIA_EXEC[@]}" snapshot verify --verify-files-percent=5
echo "Restore test OK"
