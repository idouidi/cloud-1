.PHONY: up ps logs down

DATA_ROOT ?= $(shell sed -n 's/^DATA_ROOT=//p' srcs/.env 2>/dev/null | tail -n 1)
COMPOSE = docker compose --env-file srcs/.env -f srcs/docker-compose.yml

up:
	@test -f srcs/.env || { echo "Create srcs/.env from an example first." >&2; exit 1; }
	@test -n "$(DATA_ROOT)" || { echo "Set DATA_ROOT in srcs/.env." >&2; exit 1; }
	mkdir -p "$(DATA_ROOT)/mariadb" "$(DATA_ROOT)/wordpress" "$(DATA_ROOT)/tls"
	$(COMPOSE) up -d --build --wait

ps:
	$(COMPOSE) ps

logs:
	$(COMPOSE) logs -f

down:
	$(COMPOSE) down
