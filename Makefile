.PHONY: help up down restart logs ps pull reload-prometheus clean

help:
	@echo "Monitoring Stack Makefile Targets"
	@echo "=================================="
	@echo "  make up                 - Start all containers"
	@echo "  make down               - Stop all containers"
	@echo "  make restart            - Restart all containers"
	@echo "  make logs               - Show container logs (all services)"
	@echo "  make ps                 - Show running containers"
	@echo "  make pull               - Pull latest images"
	@echo "  make reload-prometheus  - Reload Prometheus configuration without downtime"
	@echo "  make clean              - Stop containers and remove volumes (WARNING: deletes data!)"

up:
	@echo "Starting monitoring stack..."
	docker compose up -d

down:
	@echo "Stopping monitoring stack..."
	docker compose down

restart:
	@echo "Restarting monitoring stack..."
	docker compose restart

logs:
	@echo "Following container logs (Ctrl+C to exit)..."
	docker compose logs -f

ps:
	@echo "Running containers:"
	docker compose ps

pull:
	@echo "Pulling latest images..."
	docker compose pull

reload-prometheus:
	@echo "Reloading Prometheus configuration..."
	curl -X POST http://localhost:9090/-/reload && echo "✓ Prometheus configuration reloaded successfully"

clean:
	@echo "WARNING: This will stop containers and DELETE all volumes (data loss!)."
	@read -p "Are you sure? Type 'yes' to continue: " confirm && \
	if [ "$$confirm" = "yes" ]; then \
		docker compose down -v && echo "✓ Cleanup complete"; \
	else \
		echo "Cancelled."; \
	fi
