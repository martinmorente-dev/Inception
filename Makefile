NAME = inception
COMPOSE = docker compose -f srcs/docker-compose.yml

.PHONY: all build up down restart clean fclean re

all: build up

build:
	$(COMPOSE) build

up:
	$(COMPOSE) up -d

down:
	$(COMPOSE) down

restart: down up

clean: down
	$(COMPOSE) down -v
	docker system prune -f

fclean: clean
	docker rmi $(NAME)-nginx $(NAME)-wordpress $(NAME)-mariadb 2>/dev/null

re: fclean all   
