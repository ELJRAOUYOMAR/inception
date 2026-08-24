FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
		mariadb-server \
		mariadb-client \
        procps \
        && apt-get clean \
        && rm -rf /var/lib/apt/lists/*

# Create required directories
RUN mkdir -p /run/mysqld /var/lib/mysql \
	&& chown -R mysql:mysql /run/mysqld /var/lib/mysql

# Copy custom config
COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf

# Copy scripts
COPY tools/setup.sh /usr/local/bin/setup.sh
COPY tools/healthcheck.sh /usr/local/bin/healthcheck.sh
RUN chmod +x /usr/local/bin/setup.sh /usr/local/bin/healthcheck.sh

EXPOSE 3306

ENTRYPOINT ["/usr/local/bin/setup.sh"]

HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=3 CMD /usr/local/bin/healthcheck.sh