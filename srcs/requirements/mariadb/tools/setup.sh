#!/bin/bash
set -e

# Read secrets from Docker secret files
DB_ROOT_PASS="$(cat /run/secrets/db_root_password)"
DB_PASS="$(cat /run/secrets/db_password)"

# Ensure directories exist with correct permissions
mkdir -p /run/mysqld /var/log/mysql
chown -R mysql:mysql /run/mysqld /var/lib/mysql /var/log/mysql

# Initialize database if it doesn't exist yet
if [ ! -d "/var/lib/mysql/mysql" ]; then
	echo "[inception] Initializing MariaDB data directory..."
	mariadb-install-db --user=mysql --datadir=/var/lib/mysql > /dev/null

	echo "[inception] Starting temporary MariaDB server..."
	mariadbd --user=mysql --skip-networking &
	TEMP_PID=$!

	# Wait for the temporary server to be ready
	until mariadb-admin ping --silent 2>/dev/null; do
		sleep 1
	done

	echo "[inception] Configuring database and users..."
	mariadb -u root <<-EOSQL
		-- Set root password
		ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASS}';

		-- Create application database
		CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;

		-- Create application user with full access to the database
		CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASS}';
		GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';

		-- Clean up
		DELETE FROM mysql.user WHERE User='';
		DROP DATABASE IF EXISTS test;
		DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%';
		FLUSH PRIVILEGES;
	EOSQL

	echo "[inception] Stopping temporary MariaDB server..."
	kill "$TEMP_PID"
	wait "$TEMP_PID" 2>/dev/null || true

	echo "[inception] MariaDB initialization complete."
else
	echo "[inception] Starting MariaDB to verify application access..."
	mariadbd --user=mysql &
	TEMP_PID=$!

	until mariadb-admin ping --silent 2>/dev/null; do
		sleep 1
	done

	mariadb -u root -p"${DB_ROOT_PASS}" <<-EOSQL
		CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
		CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASS}';
		ALTER USER '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASS}';
		GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
		FLUSH PRIVILEGES;
	EOSQL

	kill "$TEMP_PID"
	wait "$TEMP_PID" 2>/dev/null || true
fi

echo "[inception] Starting MariaDB server..."
exec mariadbd --user=mysql
