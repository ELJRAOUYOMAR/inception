#!/bin/bash
# stop execution on the first error
set -e

# Read secrets from Docker secret files
WP_ADMIN_PASS="$(cat /run/secrets/credentials)"
DB_PASS="$(cat /run/secrets/db_password)"

cd /var/www/html

# wait for mariadb
echo "[inception] Waiting for MariaDB..."
# &>/dev/null -> Redirect both stdout and stderr to null, This suppresses noisy output while the script is waiting.
until mariadb -h mariadb -u "${MYSQL_USER}" -p"${DB_PASS}" -e "SELECT 1" "${MYSQL_DATABASE}" &>/dev/null; do
	sleep 2
done
echo "[inception] MariaDB is ready."

# Check if WordPress is already installed
if [ ! -f "/var/www/html/wp-config.php" ]; then
	echo "[inception] Downloading WordPress..."
	# download WordPress core files to the specified path, allowing root user to run the command
    wp core download --allow-root --path=/var/www/html

	echo "[inception] Configuring wp-config.php..."
    wp config create --allow-root \
		--dbname="${MYSQL_DATABASE}" \
		--dbuser="${MYSQL_USER}" \
		--dbpass="${DB_PASS}" \
		--dbhost="mariadb:3306" \
		--path=/var/www/html
    
    # Add Redis cache configuration to wp-config.php
	wp config set WP_REDIS_HOST "redis" --allow-root
	wp config set WP_REDIS_PORT "6379" --allow-root
	wp config set WP_CACHE "true" --raw --allow-root

	echo "[inception] Installing WordPress..."
	wp core install --allow-root \
		--url="https://${DOMAIN_NAME}" \
		--title="${WP_TITLE}" \
		--admin_user="${WP_ADMIN_USER}" \
		--admin_password="${WP_ADMIN_PASS}" \
		--admin_email="${WP_ADMIN_EMAIL}" \
		--skip-email \
		--path=/var/www/html

	echo "[inception] Creating second user (editor)..."
	wp user create "${WP_USER}" "${WP_USER_EMAIL}" \
		--allow-root \
		--role=editor \
		--user_pass="${WP_ADMIN_PASS}" \
		--path=/var/www/html

	# Install and activate Redis Object Cache plugin
	echo "[inception] Setting up Redis Object Cache..."
	wp plugin install redis-cache --activate --allow-root --path=/var/www/html
	wp redis enable --allow-root --path=/var/www/html 2>/dev/null || true

	chown -R www-data:www-data /var/www/html

	echo "[inception] WordPress installation complete."

else
	echo "[inception] WordPress already installed, skipping setup."
fi

# start php-fpm in the foreground to keep the container running
echo "[inception] Starting php-fpm..."
exec php-fpm8.2 -F