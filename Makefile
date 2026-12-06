.PHONY: help init bucket repo-create repo-connect up down logs policy snapshot list restore-test dump status
help:
	@echo "make init          copy .env.example -> .env"
	@echo "make bucket        create private S3 bucket (aws cli)"
	@echo "make repo-create   create encrypted repository in S3 (first time)"
	@echo "make repo-connect  connect to an existing repository (new host / DR)"
	@echo "make up            start Kopia server (https://127.0.0.1:51515)"
	@echo "make policy        apply schedule + retention"
	@echo "make snapshot      dump MySQL + snapshot now"
	@echo "make list          list snapshots"
	@echo "make restore-test  restore latest dump snapshot + verify"
	@echo "make down | logs | status | dump"
init:
	@test -f .env || cp .env.example .env
bucket:
	./scripts/s3-bucket.sh
repo-create:
	./scripts/repo-create.sh create
repo-connect:
	./scripts/repo-create.sh connect
up:
	docker compose up -d
down:
	docker compose down
logs:
	docker compose logs -f kopia
policy:
	./scripts/policy.sh
snapshot:
	./scripts/snapshot.sh
list:
	docker compose exec -T kopia kopia snapshot list --all
restore-test:
	./scripts/restore-test.sh
dump:
	./scripts/mysql-dump.sh
status:
	docker compose exec -T kopia kopia repository status
