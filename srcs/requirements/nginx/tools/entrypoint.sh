#!/bin/bash
set -e

mkdir -p /etc/nginx/ssl

# Generate SSL certificate if it does not exist
if [ ! -f /etc/nginx/ssl/inception.key ] || [ ! -f /etc/nginx/ssl/inception.crt ]; then
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout /etc/nginx/ssl/inception.key \
        -out /etc/nginx/ssl/inception.crt \
        -subj "/C=ES/ST=Andalucia/L=Malaga/O=42/CN=${DOMAIN_NAME}"
fi

mkdir -p /tmp/nginx-conf

envsubst '${DOMAIN_NAME}' \
    < /etc/nginx/conf.d/nginx.conf.template \
    > /tmp/nginx-conf/default.conf

nginx -t

exec nginx -g 'daemon off;'
