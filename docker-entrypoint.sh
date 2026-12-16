#!/bin/sh
set -e

chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache
chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache

php artisan storage:link --force 2>/dev/null || true

if [ -z "$APP_KEY" ]; then
  export APP_KEY=$(php artisan key:generate --show)
fi

if [ -n "$DB_HOST" ]; then
  php artisan migrate --force
  php artisan db:seed --force
fi

exec "$@"
