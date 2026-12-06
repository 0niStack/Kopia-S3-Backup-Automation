#!/usr/bin/env bash
# Consistent logical MySQL dump into $DUMPS_DIR (Kopia snapshots that folder).
# Do NOT back up /var/lib/mysql directly while MySQL is running.
source "$(dirname "$0")/common.sh"
OUT="$DUMPS_DIR/mysql-$(date +%F_%H%M).sql.gz"
OPTS=(--all-databases --single-transaction --routines --events --triggers)
if [ -n "${MYSQL_CONTAINER:-}" ]; then
  docker exec -e MYSQL_PWD="$MYSQL_PASSWORD" "$MYSQL_CONTAINER" \
    mysqldump -u"$MYSQL_USER" "${OPTS[@]}" | gzip > "$OUT"
else
  MYSQL_PWD="$MYSQL_PASSWORD" mysqldump -h"$MYSQL_HOST" -u"$MYSQL_USER" "${OPTS[@]}" | gzip > "$OUT"
fi
find "$DUMPS_DIR" -name 'mysql-*.sql.gz' -mtime +"$DUMP_KEEP_DAYS" -delete
echo "Dump written: $OUT"
