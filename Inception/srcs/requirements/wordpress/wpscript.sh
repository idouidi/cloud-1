#!/bin/bash
set -e

cd /var/www/html/wordpress

case "$(printf '%s' "$ADMIN_USER" | tr '[:upper:]' '[:lower:]')" in
	*admin*) echo "ADMIN_USER must not contain 'admin'." >&2; exit 1 ;;
esac

if [ ! -f wp-config.php ]; then
	wp config create --allow-root \
		--dbname="$SQL_DATABASE" --dbuser="$SQL_USER" \
		--dbpass="$SQL_PASSWORD" --dbhost="$SQL_HOST"
fi

for attempt in {1..30}; do
	wp db check --allow-root >/dev/null 2>&1 && break
	sleep 2
done
wp db check --allow-root >/dev/null || { echo "WordPress cannot connect to MariaDB" >&2; exit 1; }

if ! wp core is-installed --allow-root; then
	wp core install --allow-root \
		--url="https://$DOMAIN_NAME" --title="$SITE_TITLE" \
		--admin_user="$ADMIN_USER" --admin_password="$ADMIN_PASSWORD" \
		--admin_email="$ADMIN_EMAIL"
	wp rewrite structure '/%postname%/' --allow-root
	mkdir -p wp-content/uploads
	chown -R www-data:www-data wp-content
fi

if [ "$(wp core version --allow-root)" != "$WORDPRESS_VERSION" ]; then
	wp core update --allow-root --version="$WORDPRESS_VERSION"
	wp core update-db --allow-root
fi

wp option update home "https://$DOMAIN_NAME" --allow-root
wp option update siteurl "https://$DOMAIN_NAME" --allow-root

if ! wp user get "$USER1_LOGIN" --allow-root >/dev/null 2>&1; then
	wp user create "$USER1_LOGIN" "$USER1_MAIL" \
		--role=author --user_pass="$USER1_PASS" --allow-root
fi

exec /usr/sbin/php-fpm84 -F -R
