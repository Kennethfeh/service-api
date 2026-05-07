AWS_VAULT ?= aws-vault exec default --no-session --
ENV       ?= dev
TF        := $(AWS_VAULT) terraform -chdir=envs/$(ENV)

.PHONY: help install up down test lint fmt build scan run migrate \
        init plan apply outputs destroy validate

help:
	@echo "  install   - install python deps"
	@echo "  up        - start postgres"
	@echo "  down      - stop postgres"
	@echo "  test      - run pytest"
	@echo "  lint      - ruff + mypy"
	@echo "  fmt       - ruff format + terraform fmt"
	@echo "  build     - docker build"
	@echo "  scan      - trivy scan local image"
	@echo "  run       - run app locally"
	@echo "  migrate   - alembic upgrade head"
	@echo "  init      - terraform init (envs/$(ENV))"
	@echo "  plan      - terraform plan"
	@echo "  apply     - terraform apply"
	@echo "  outputs   - terraform output -json"
	@echo "  destroy   - terraform destroy"
	@echo "  validate  - terraform validate"

install:
	uv sync

up:
	docker compose up -d

down:
	docker compose down

test:
	uv run pytest

lint:
	uv run ruff check .
	uv run mypy app

fmt:
	uv run ruff format .
	uv run ruff check --fix .
	terraform fmt -recursive

build:
	docker build -t service-api:local .

scan:
	trivy image --severity HIGH,CRITICAL service-api:local

run:
	uv run uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

migrate:
	uv run alembic upgrade head

init:
	$(TF) init

plan:
	$(TF) plan

apply:
	$(TF) apply

outputs:
	@$(TF) output -json

destroy:
	$(TF) destroy

validate:
	$(TF) validate
