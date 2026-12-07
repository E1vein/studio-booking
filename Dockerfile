# install dependency PHP
FROM composer:2 AS vendor
WORKDIR /app
COPY composer.json composer.lock ./
RUN composer install --no-interaction --no-scripts --no-autoloader \
    --prefer-dist --ignore-platform-reqs

# build aset Vite
FROM node:20 AS assets
WORKDIR /app
COPY package*.json ./
RUN npm ci || npm install
COPY . .
COPY --from=vendor /app/vendor ./vendor
RUN npm run build

# buat image Apache + PHP
FROM php:8.3-apache

# instalisasi paket
RUN apt-get update && apt-get install -y \
    libpq-dev libzip-dev libpng-dev libonig-dev unzip git \
    && docker-php-ext-install pdo pdo_pgsql pgsql zip mbstring gd bcmath \
    && a2enmod rewrite \
    && sed -i '/Alias \/icons\//d' /etc/apache2/mods-available/alias.conf \
    && git config --system --add safe.directory /var/www/html \
    && rm -rf /var/lib/apt/lists/*

# konfigurasi composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' \
    /etc/apache2/sites-available/*.conf /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

# pengaturan isi folder
WORKDIR /var/www/html
COPY . .
COPY --from=vendor /app/vendor ./vendor
COPY --from=assets /app/public/build ./public/build

RUN composer dump-autoload --optimize \
    && mkdir -p storage/framework/cache storage/framework/sessions storage/framework/views storage/logs bootstrap/cache \
    && chown -R www-data:www-data storage bootstrap/cache \
    && chmod -R 775 storage bootstrap/cache
