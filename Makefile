.PHONY: install dev test lint typecheck build docker-up docker-down seed

install:
	python -m venv .venv
	.venv/Scripts/python -m pip install -r apps/api/requirements.txt
	npm install

dev:
	.venv/Scripts/python -m uvicorn apps.api.okx_smart_api.main:app --reload --host 0.0.0.0 --port 8000

test:
	.venv/Scripts/python -m pytest

lint:
	.venv/Scripts/python -m ruff check .
	npm run lint

typecheck:
	.venv/Scripts/python -m mypy packages apps/api
	npm run typecheck

build:
	npm run build

docker-up:
	docker compose up --build

docker-down:
	docker compose down

seed:
	.venv/Scripts/python scripts/seed_demo.py
