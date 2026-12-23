COMPOSE = docker compose -f srcs/docker-compose.yml

.PHONY: all build up down restart clean secrets volumes  fclean re

all: build up

build:
	$(COMPOSE) build

up:
	$(COMPOSE) up -d

down:
	$(COMPOSE) down

restart: down up

secrets:
	mkdir -p secrets	
	[ -f secrets/db_password.txt ] || echo "CHANGE_ME" > secrets/db_password.txt	
	[ -f secrets/db_root_password.txt ] || echo "CHANGE_ME" > secrets/db_root_password.txt
	[ -f secrets/wordpress_db_password.txt ] || echo "CHANGE_ME" > secrets/wordpress_db_password.txt
	[ -f secrets/wordpress_db_root_password.txt ] || echo "CHANGE_ME" > secrets/wordpress_db_root_password.txt
	[ -f secrets/wp_admin_password.txt ] || echo "CHANGE_ME" > secrets/wp_admin_password.txt
	[ -f secrets/wp_user_password.txt ] || echo "CHANGE_ME" > secrets/wp_user_password.txt

volumes:
		mkdir -p ../data/wp_data ../data/db_data

clean: down
	$(COMPOSE) down -v
	docker system prune -f

fclean: clean
	docker rmi nginx-img wordpress-img mariadb-img 2>/dev/null; true
	sudo rm -fr /home/mmorente/data/

re: fclean all   
