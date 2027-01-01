COMPOSE_FILE	= srcs/docker-compose.yml
ENV_FILE		= srcs/.env
DATA_DIR		= /home/oel-jrao/data

all: setup build up

setup:
	@mkdir -p $(DATA_DIR)/wordpress
	@mkdir -p $(DATA_DIR)/mariadb
	
build:
	docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) build		# Build the images

up:
	docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) up -d		# Start the containers in detached mode

down:
	docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) down		# Stop and remove the containers, networks, and volumes defined in the Compose file

stop:
	docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) stop		# Stop the containers

start:
	docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) start		# Start the containers

restart:
	docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) restart	# Restart the containers

status:
	docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) ps			# Show the status of the containers

logs:
	docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) logs

clean: down
	docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) down -v	# Remove the containers, networks, and volumes defined in the Compose file

fclean: clean	# Remove the containers, networks, and volumes defined in the Compose file, and also remove the images and data directories
	docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) down --rmi all -v
	@sudo rm -rf $(DATA_DIR)/wordpress $(DATA_DIR)/mariadb
	@docker system prune -af --volumes 2>/dev/null || true

re: fclean all	# Remove the containers, networks, and volumes defined in the Compose file, remove the images and data directories, and then rebuild and start the containers

.PHONY: all setup build up down stop start restart status logs clean fclean re
