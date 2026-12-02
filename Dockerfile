FROM php:8.3-apache
RUN docker-php-ext-install pdo_mysql && a2enmod rewrite
# La raíz web es /public: el resto del código no es accesible por URL
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf \
 && sed -ri -e 's!AllowOverride None!AllowOverride All!g' /etc/apache2/apache2.conf
# No mostrar la versión de PHP ni errores en pantalla
RUN { echo 'expose_php = Off'; echo 'display_errors = Off'; echo 'log_errors = On'; } > /usr/local/etc/php/conf.d/seguridad.ini
