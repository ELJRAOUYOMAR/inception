FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
		python3 \
	&& apt-get clean \
	&& rm -rf /var/lib/apt/lists/*

# Copy static website files
COPY site/ /var/www/static/

EXPOSE 8080

WORKDIR /var/www/static

CMD ["python3", "-m", "http.server", "8080", "--bind", "0.0.0.0"]