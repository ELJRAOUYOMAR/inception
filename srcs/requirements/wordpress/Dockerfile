FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
		php8.2-fpm \
		php8.2-mysql \
		php8.2-redis \
		php8.2-curl \
		php8.2-gd \
		php8.2-intl \
		php8.2-mbstring \
		php8.2-xml \
		php8.2-zip \
		mariadb-client \
		curl \
		ca-certificates \
		less \
	&& apt-get clean \
	&& rm -rf /var/lib/apt/lists/*

# Install WP-CLI
RUN curl -o /usr/local/bin/wp https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
	&& chmod +x /usr/local/bin/wp

# Create working directory
RUN mkdir -p /var/www/html /run/php \
	&& chown -R www-data:www-data /var/www/html

# Copy php-fpm pool configuration
COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf

# Copy setup script
COPY tools/setup.sh /usr/local/bin/setup.sh
RUN chmod +x /usr/local/bin/setup.sh

WORKDIR /var/www/html

EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/setup.sh"]
