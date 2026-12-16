include .env
export

export PROJECT_ROOT=$(shell pwd)

env-up:
	docker compose up -d todoapp-postgres

env-down:
	docker compose down todoapp-postgres

env-cleanup:
	@read -p "Очистить все volume файлы? [y/N]:" ans; \
	if [ "$$ans" = "y" ]; then \
		docker compose down todoapp-postgres port-forward && \
		rm -rf ${PROJECT_ROOT}/out/pgdata && \
		echo "Файлы окружения очищены"; \
	else \
  		echo "Отмена очистки"; \
  	fi

env-port-forward:
	@docker compose up -d port-forward

env-port-close:
	@docker compose down port-forward

migrate-create: 
	@if [ -z "$(seq)" ]; then \ 
			echo "Отсутствует параметр seq."; \
  		exit 1; \
  	fi;
	@docker compose run --rm todoapp-postgres-migrate \
		create \
		-ext sql \
		-dir /migrations \
		-seq "$(seq)"

migrate-up:
	@make migrate-action action=up

migrate-down:
	@make migrate-action action=down
migrate-action:
	@if [ -z "$(action)" ]; then \
  		echo "Отсутствует параметр action. Например: action=up"; \
  		exit 1; \
  	fi;
	@docker compose run --rm todoapp-postgres-migrate \
   		-path /migrations \
   		-database postgres://${POSTGRES_USER}:${POSTGRES_PASSWORD}@todoapp-postgres:5432/${POSTGRES_DB}?sslmode=disable \
   		"$(action)"

logs-cleanup:
	@read -p "Очистить все log файлы? [y/N]:" ans; \
	if [ "$$ans" = "y" ]; then \
		rm -rf ${PROJECT_ROOT}/out/logs && \
		echo "Файлы логов очищены"; \
	else \
  		echo "Отмена очистки"; \
  	fi

todoapp-run:
	@export LOGGER_FOLDER=${PROJECT_ROOT}/out/logs && \
	export POSTGRES_HOST=localhost && \
	go mod tidy && \
	go run ${PROJECT_ROOT}/cmd/todoapp/main.go
