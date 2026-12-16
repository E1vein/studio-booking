#!/bin/sh
set -e

# Pastikan permission folder writable aman
chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache
chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache

# Buat symlink storage jika belum ada
php artisan storage:link --force 2>/dev/null || true

# Jika APP_KEY kosong di environment, generate sementara untuk runtime ini
if [ -z "$APP_KEY" ]; then
  export APP_KEY=$(php artisan key:generate --show)
fi

# Jalankan migrasi jika DB_HOST terkonfigurasi
if [ -n "$DB_HOST" ]; then
  php artisan migrate --force
fi

exec "$@"
