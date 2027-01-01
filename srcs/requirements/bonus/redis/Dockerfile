FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
		redis-server \
	&& apt-get clean \
	&& rm -rf /var/lib/apt/lists/*

# Copy custom Redis config
COPY conf/redis.conf /etc/redis/redis.conf

EXPOSE 6379

CMD ["redis-server", "/etc/redis/redis.conf"]
