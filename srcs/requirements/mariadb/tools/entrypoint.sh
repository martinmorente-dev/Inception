#!/bin/sh
set -eu

DB_PASS="$(cat "$MARIADB_PASSWORD_FILE")"
DB_ROOT_PASS="$(cat "$MARIADB_ROOT_PASSWORD_FILE")"

INITIALIZE=false

mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld

# Initialize database only once
if [ ! -d /var/lib/mysql/mysql ]; then
    INITIALIZE=true
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql
fi

# Start temporary MariaDB server
mariadbd --user=mysql --datadir=/var/lib/mysql \
    --skip-networking \
    --socket=/run/mysqld/mysqld.sock &

pid="$!"

# Wait for MariaDB
until mariadb-admin --socket=/run/mysqld/mysqld.sock ping --silent 2>/dev/null; do
    sleep 1
done

# Select authentication method depending on initialization
if [ "$INITIALIZE" = true ]; then
    mariadb --socket=/run/mysqld/mysqld.sock -u root <<-EOSQL
        ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASS}';
EOSQL
else
    mariadb --socket=/run/mysqld/mysqld.sock -u root \
        -p"${DB_ROOT_PASS}" <<-EOSQL
        SELECT 1;
EOSQL
fi

# Create database and configure user
mariadb --socket=/run/mysqld/mysqld.sock -u root \
    -p"${DB_ROOT_PASS}" <<-EOSQL

    CREATE DATABASE IF NOT EXISTS \`${MARIADB_DATABASE}\`;

    CREATE USER IF NOT EXISTS '${MARIADB_USER}'@'%'
        IDENTIFIED BY '${DB_PASS}';

    ALTER USER '${MARIADB_USER}'@'%'
        IDENTIFIED BY '${DB_PASS}';

    GRANT ALL PRIVILEGES ON \`${MARIADB_DATABASE}\`.*
        TO '${MARIADB_USER}'@'%';

    FLUSH PRIVILEGES;
EOSQL

# Stop temporary server
mariadb-admin --socket=/run/mysqld/mysqld.sock \
    -u root -p"${DB_ROOT_PASS}" shutdown

wait "$pid" || true

# Start MariaDB normally
exec "$@"
