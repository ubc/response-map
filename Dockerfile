FROM php:8.5.13-apache

ENV DB_HOST localhost
ENV DB_PORT 3306
ENV DB_NAME response_map
ENV DB_USERNAME rmap_user
ENV DB_PASSWORD rmap_pass
ENV ADMIN_PASSWORD randompass
ENV OAUTH_CONSUMER {"key": "secret"}

RUN apt-get update && apt-get install -y \
        libfreetype6-dev \
        libjpeg62-turbo-dev \
        libpng-dev \
        libmcrypt-dev \
        libmagickwand-dev libmagickcore-dev \
    && docker-php-ext-install -j$(nproc) mysqli \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) gd \
    && pecl install imagick \
    && docker-php-ext-enable imagick

# Apache comes preinstalled in php:*-apache and is not refreshed by the install above;
# upgrade it so Debian security fixes land without waiting for a new php base image
# (e.g. 2.4.72-1~deb13u1, Dec 2026 httpd CVEs).
RUN apt-get update \
    && apt-get install -y --no-install-recommends --only-upgrade \
        apache2 apache2-bin apache2-data apache2-utils \
    && rm -rf /var/lib/apt/lists/*

COPY . /var/www/html/
