#!/bin/sh
set -eu

DB_PASS="$(cat /run/secrets/db_password)"
ADMIN_PASS="$(cat /run/secrets/wp_admin_password)"
USER_PASS="$(cat /run/secrets/wp_user_password)"

wp() { php -d memory_limit=512M /usr/local/bin/wp --allow-root "$@"; }

# Wait to mariadb max 30 tries
i=0
until mariadb-admin ping -h mariadb \
    -u"$MARIADB_USER" -p"$DB_PASS" --silent; do
  i=$((i + 1))
  [ "$i" -lt 30 ] || {
    echo "MariaDB no responde" >&2
    exit 1
  }
  sleep 1
done

# Download and configure
[ -f wp-load.php ] || wp core download
[ -f wp-config.php ] || wp config create --dbname="$DB_NAME" \
  --dbuser="$MARIADB_USER" --dbpass="$DB_PASS" --dbhost=mariadb:3306

# Install and create the admin
wp core is-installed || wp core install --url="https://$DOMAIN_NAME" \
  --title="Inception" --admin_user="$WP_ADMIN_USER" \
  --admin_password="$ADMIN_PASS" --admin_email="$WP_ADMIN_EMAIL" --skip-email

# Second User
wp user get "$WP_USER" >/dev/null 2>&1 || wp user create "$WP_USER" \
  "$WP_USER_EMAIL" --role=author --user_pass="$USER_PASS"

chown -R nobody:nobody /var/www/html
exec "$@"
