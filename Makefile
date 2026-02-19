EXEC=docker-compose exec app
EXEC_RUN=docker-compose run --rm --entrypoint
EXEC_DB=docker-compose exec db
COMPOSE_CMD=docker-compose
CLEAN_EXTRAS=

build:
	${COMPOSE_CMD} build

setup: build db_start db_prepare db_seed

start:
	$(COMPOSE_CMD) up

stop:
	${COMPOSE_CMD} stop

bash:
	${EXEC} /bin/sh

server:
	$(EXEC) env RUBY_DEBUG_OPEN=true bin/rails server -b 0.0.0.0

db_start:
	${COMPOSE_CMD} up -d db

db_prepare: db_ready
	${EXEC_RUN} "rails db:prepare" app

db_ready:
	${EXEC_DB} sh -c "until pg_isready -U postgres; do sleep 1; hostname;echo 'Waiting postgres to be ready...'; done"

db_seed: db_ready
	${EXEC_RUN} "rails db:seed" app