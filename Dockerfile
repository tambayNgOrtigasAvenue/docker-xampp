FROM php:8.4-apache

# Install system dependencies
RUN apt-get update && apt-get install -y \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    libzip-dev \
    libxml2-dev \
    libonig-dev \
    libcurl4-openssl-dev \
    libssl-dev \
    unzip \
    git \
    curl \
    nano \
    vim \
    default-mysql-client \
    && rm -rf /var/lib/apt/lists/*

# Configure and install GD
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install gd

# Install PHP extensions (all XAMPP extensions)
RUN docker-php-ext-install \
    pdo \
    pdo_mysql \
    mysqli \
    mbstring \
    exif \
    zip \
    intl \
    xml \
    soap \
    sockets \
    opcache \
    curl \
    bcmath

# Install Xdebug for debugging
RUN pecl install xdebug && docker-php-ext-enable xdebug

# Install Redis extension
RUN pecl install redis && docker-php-ext-enable redis

# Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Enable Apache modules
RUN a2enmod rewrite headers ssl

# Create log directories
RUN mkdir -p /var/log/php

# Set working directory
WORKDIR /var/www/html

# Copy custom PHP configuration
COPY php.ini /usr/local/etc/php/conf.d/
COPY xdebug.ini /usr/local/etc/php/conf.d/

# Create non-root user (security)
RUN useradd -m -s /bin/bash dockeruser && \
    usermod -a -G www-data dockeruser

# Set proper permissions
RUN chown -R dockeruser:www-data /var/www/html && \
    chmod -R 775 /var/www/html

USER dockeruser

EXPOSE 80 443

CMD ["apache2-foreground"]