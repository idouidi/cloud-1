#!/bin/bash
set -e

socket=/var/run/mysqld/mysqld.sock

for name in "$SQL_DATABASE" "$SQL_USER"; do
	if [[ ! "$name" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
		echo "SQL_DATABASE and SQL_USER must contain only letters, digits and underscores." >&2
		exit 1
	fi
done

sql_escape() {
	local value="${1//\\/\\\\}"
	value="${value//\'/\'\'}"
	printf '%s' "$value"
}

mkdir -p /var/run/mysqld /var/log/mysql
chown -R mysql:mysql /var/run/mysqld /var/log/mysql /var/lib/mysql

if [ ! -d "/var/lib/mysql/mysql" ]; then
	mysql_install_db --user=mysql --datadir=/var/lib/mysql --basedir=/usr
fi

mysqld --user=mysql --skip-networking --socket="$socket" &
mysql_pid=$!

for i in {1..30}; do
	mysqladmin --socket="$socket" ping --silent && break
	sleep 1
done

mysqladmin --socket="$socket" ping --silent || { echo "MariaDB did not start" >&2; exit 1; }

if mysql --socket="$socket" -uroot -e "SELECT 1" >/dev/null 2>&1; then
	mysql_root=(mysql --socket="$socket" -uroot)
else
	mysql_root=(mysql --socket="$socket" -uroot "-p${SQL_ROOT_PASSWORD}")
fi

"${mysql_root[@]}" <<SQL
CREATE DATABASE IF NOT EXISTS \`$SQL_DATABASE\`;
CREATE USER IF NOT EXISTS '$SQL_USER'@'%' IDENTIFIED BY '$(sql_escape "$SQL_PASSWORD")';
ALTER USER '$SQL_USER'@'%' IDENTIFIED BY '$(sql_escape "$SQL_PASSWORD")';
GRANT ALL PRIVILEGES ON \`$SQL_DATABASE\`.* TO '$SQL_USER'@'%';
ALTER USER 'root'@'localhost' IDENTIFIED BY '$(sql_escape "$SQL_ROOT_PASSWORD")';
SQL

mysqladmin --socket="$socket" -uroot -p"$SQL_ROOT_PASSWORD" shutdown

wait "${mysql_pid}" || true

exec mysqld --user=mysql --socket="$socket"
