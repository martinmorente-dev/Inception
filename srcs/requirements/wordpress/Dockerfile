FROM alpine:3.21

# PHP, php-fpm, extensions and client of MariaDB
RUN apk add --no-cache \
    php84 php84-fpm php84-mysqli php84-phar php84-mbstring \
    php84-curl php84-dom php84-xml php84-openssl php84-gd \
    php84-zip php84-session mariadb-client php84-tokenizer curl

# WP-CLI, to install wordpress and create the users
RUN ln -sf /usr/bin/php84 /usr/bin/php \
    && curl -fsSL -o /usr/local/bin/wp \
       https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x /usr/local/bin/wp

WORKDIR /var/www/html
COPY ./tools/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

COPY ./conf/www.conf /etc/php84/php-fpm.d/www.conf

ENTRYPOINT ["/entrypoint.sh"]
CMD ["php-fpm84", "-F"]
