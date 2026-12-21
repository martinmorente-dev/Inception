#!/bin/sh

# If it's the first time the bbdd is innitialice, start BD
if [ ! -d /var/lib/mysql/mysql ]; then
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql
fi

exec "$@"   
