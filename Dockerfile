FROM php:8.2-fpm

# 1. Installer les dépendances système
RUN apt-get update && apt-get install -y \
    libonig-dev \
    libzip-dev \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    unzip \
    git \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install pdo pdo_mysql mbstring exif pcntl bcmath gd zip

# 2. Installer Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# 3. Définir le répertoire de travail
WORKDIR /var/www

# 4. Copier d'abord les fichiers de dépendances (Optimisation du cache Docker)
COPY composer.json composer.lock ./

# 5. Installer les dépendances sans lancer les scripts (pour éviter les erreurs à ce stade)
RUN composer install --no-scripts --no-autoloader

# 6. Copier le reste du code de l'application
COPY . .

# 7. Donner les permissions à l'utilisateur www-data (Crucial pour Laravel)
RUN chown -R www-data:www-data /var/www/storage /var/www/bootstrap/cache

# 8. Finaliser l'installation de Composer
RUN composer dump-autoload --optimize

EXPOSE 9000
CMD ["php-fpm"]


