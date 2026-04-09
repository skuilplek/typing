FROM docker.io/library/php:8.3-apache AS builder

WORKDIR /var/www/html

# Copy application source into the build stage.
COPY index.php ./
COPY theme ./theme


FROM docker.io/library/php:8.3-apache AS runtime

WORKDIR /var/www/html

# Production-oriented Apache tuning.
RUN a2enmod rewrite headers expires \
    && sed -ri \
        -e 's!^ServerTokens\s+.*!ServerTokens Prod!' \
        -e 's!^ServerSignature\s+.*!ServerSignature Off!' \
        /etc/apache2/conf-available/security.conf \
    && printf '%s\n' \
        'Header always unset X-Powered-By' \
        'FileETag None' \
        > /etc/apache2/conf-available/custom-security.conf \
    && a2enconf custom-security

# Copy built application from builder stage.
COPY --from=builder /var/www/html /var/www/html

# Prepare writable data mount point.
RUN mkdir -p /var/www/html/data \
    && chown -R www-data:www-data /var/www/html/data

VOLUME ["/var/www/html/data"]

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
  CMD php -r '$ok=@file_get_contents("http://127.0.0.1/index.php"); exit($ok===false?1:0);'