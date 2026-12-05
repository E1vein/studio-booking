#!/bin/sh
set -e

[ -f .env ] || cp .env.example .env

docker compose build

if ! grep -q '^APP_KEY=base64' .env; then
  KEY=$(docker compose run --rm --no-deps -T web php artisan key:generate --show)
  sed -i.bak "s|^APP_KEY=.*|APP_KEY=$KEY|" .env && rm -f .env.bak
fi

docker compose up -d
docker compose exec -T web php artisan migrate --seed --force
docker compose exec -T web chown -R www-data:www-data database storage bootstrap/cache
docker compose exec -T web php artisan storage:link || true

echo "Selesai. Buka http://localhost:8080"
