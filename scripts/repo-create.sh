#!/usr/bin/env bash
# One-off: create (or connect to) the encrypted S3 repository.
# Must run BEFORE `make up` because the server needs a connected repository.
source "$(dirname "$0")/common.sh"
MODE="${1:-create}"   # create | connect
docker compose run --rm --no-deps kopia repository "$MODE" s3 \
  --bucket="$S3_BUCKET" --region="$S3_REGION" --prefix="$S3_PREFIX" \
  --access-key="$S3_ACCESS_KEY" --secret-key="$S3_SECRET_KEY" \
  --override-hostname="$KOPIA_HOSTNAME" --override-username=root
