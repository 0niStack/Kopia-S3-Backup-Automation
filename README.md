# kopia-s3-backup

Kopia server (Docker) backing up host folders, Docker volumes and MySQL dumps
to an **encrypted** AWS S3 repository, with scheduled snapshots and retention.
Based on the Formable "Scheduled Backups to S3" article, hardened.

## What changed vs the article
| Article | Here |
|---|---|
| `kopia:latest` | pinned `KOPIA_VERSION` |
| `--insecure`, CSRF checks off, UI on 0.0.0.0 | HTTPS (`--tls-generate-cert`), published on 127.0.0.1 |
| passwords inline | `.env` (gitignored) |
| `privileged`, `SYS_ADMIN`, FUSE, apparmor off | removed (only needed for `kopia mount`) |
| raw copy of `/var/lib/mysql` | `mysqldump --single-transaction` into `dumps/` |
| S3 repo step skipped | `make repo-create` + least-privilege IAM policy |

## Layout
```
compose.yaml  .env.example  Makefile  iam-policy.json
scripts/  common.sh s3-bucket.sh repo-create.sh policy.sh snapshot.sh
          mysql-dump.sh restore-test.sh cron.example
```

## Run (in order)
```bash
make init && nano .env          # set passwords, bucket, host paths
make bucket                     # private bucket (needs aws cli); creates iam-policy.generated.json
# In AWS: create an IAM user, attach iam-policy.generated.json, put keys in .env
make repo-create                # creates the encrypted repo in S3 (run once)
make up                         # start the server
make policy                     # schedule + retention
make snapshot                   # first backup now
make list
make restore-test               # prove restores work
```

## Web UI
Listens on `https://127.0.0.1:51515` (self-signed cert, login = `KOPIA_SERVER_USERNAME`/`PASSWORD`).
From your laptop: `ssh -L 51515:127.0.0.1:51515 user@server`, then open https://localhost:51515.
For a public URL, put a TLS reverse proxy in front and set `UI_BIND`.

## Schedule
- 01:30 MySQL dump (host cron, see `scripts/cron.example`)
- 02:00 Kopia snapshots of `/data/home`, `/data/docker-volumes`, `/data/dumps` (`SNAPSHOT_TIME`)
- Retention: latest 5, 7 daily, 4 weekly, 6 monthly, 1 annual (edit in `.env`, re-run `make policy`)

## MySQL
Create a read-only dump user:
```sql
CREATE USER 'backup'@'%' IDENTIFIED BY 'change-me';
GRANT SELECT, SHOW VIEW, RELOAD, PROCESS, EVENT, TRIGGER, LOCK TABLES ON *.* TO 'backup'@'%';
```
Dumping from a container? Set `MYSQL_CONTAINER=<name>`.

## Restore / disaster recovery
- Files: UI -> Snapshots -> pick one -> Restore, or `docker compose exec kopia kopia snapshot restore <id> /restore/x` (appears in `./restore`).
- New server: `cp .env` (same `KOPIA_PASSWORD`!), `make repo-connect`, `make up`.
- Database: `gunzip -c restore/.../mysql-*.sql.gz | mysql -u root -p`.

## Notes
- Keep `KOPIA_PASSWORD` somewhere safe outside this server; without it the S3 data is unrecoverable.
- Docker volume snapshots of running databases are crash-consistent only; rely on the dumps for DBs.
- Optional: enable S3 versioning / lifecycle rules for ransomware protection.
