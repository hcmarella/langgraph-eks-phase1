.PHONY: run test docker-build deploy-dev

run:
	uvicorn app.main:app --reload --port 8000

test:
	pytest -q

docker-build:
	docker build -t langgraph-agent:dev .

deploy-dev:
	./scripts/deploy-dev.sh
