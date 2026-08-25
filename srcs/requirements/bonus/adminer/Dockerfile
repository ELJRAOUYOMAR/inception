FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
		php8.2-cli \
		php8.2-mysql \
		curl \
		ca-certificates \
	&& apt-get clean \
	&& rm -rf /var/lib/apt/lists/*

# Download Adminer
RUN mkdir -p /var/www/adminer \
	&& curl -L -o /var/www/adminer/index.php \
		https://github.com/vrana/adminer/releases/download/v4.8.1/adminer-4.8.1.php

EXPOSE 8080

WORKDIR /var/www/adminer

CMD ["php", "-S", "0.0.0.0:8080", "-t", "/var/www/adminer"]
