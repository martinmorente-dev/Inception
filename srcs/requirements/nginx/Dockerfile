FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
        nginx \
        openssl \
        gettext-base \
	curl \
    && rm -rf /var/lib/apt/lists/*

# Change the Nginx PID file location to /tmp to allow writing when the container uses a read-only filesystem.
RUN sed -i 's|pid /run/nginx.pid;|pid /tmp/nginx.pid;|' /etc/nginx/nginx.conf

RUN sed -i \
    -e 's|error_log /var/log/nginx/error.log;|error_log /dev/stderr;|' \
    -e 's|access_log /var/log/nginx/access.log;|access_log /dev/stdout;|' \
    /etc/nginx/nginx.conf

# Configure Nginx to load the generated configuration from /tmp
RUN sed -i 's|/etc/nginx/conf.d|/tmp/nginx-conf|' /etc/nginx/nginx.conf

# Config of nginx
COPY conf/nginx.conf /etc/nginx/conf.d/nginx.conf.template
RUN rm -f /etc/nginx/sites-enabled/default

COPY tools/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

# Certification tls generation
ARG DOMAIN_NAME
RUN mkdir -p /etc/nginx/ssl && \
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/inception.key \
    -out /etc/nginx/ssl/inception.crt \
    -subj "/C=ES/ST=Andalucia/L=Malaga/O=42/CN=${DOMAIN_NAME}"

# Allow the Nginx user to read the SSL certificates
RUN chown -R 101:101 /etc/nginx/ssl && \
    chmod 500 /etc/nginx/ssl && \
    chmod 400 /etc/nginx/ssl/inception.key && \
    chmod 444 /etc/nginx/ssl/inception.crt

EXPOSE 443

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
