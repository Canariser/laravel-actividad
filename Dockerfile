FROM php:8.4-apache

# 1. Instalar herramientas y extensiones PHP
RUN apt-get update && apt-get install -y \
    git unzip libpq-dev libonig-dev libxml2-dev \
    && docker-php-ext-install pdo_pgsql mbstring xml

# 2. Habilitar mod_rewrite
RUN a2enmod rewrite

# 3. Configurar Apache para Laravel
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public

RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' \
    /etc/apache2/sites-available/*.conf

# 4. Instalar Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# 5. Copiar el proyecto
WORKDIR /var/www/html
COPY . .

# 6. Instalar dependencias de producción
RUN composer install --no-dev --optimize-autoloader --no-interaction

# 7. Configurar permisos
RUN chown -R www-data:www-data storage bootstrap/cache

EXPOSE 80

# 8. Ejecutar migraciones e iniciar Apache
CMD php artisan migrate --force && apache2-foreground
