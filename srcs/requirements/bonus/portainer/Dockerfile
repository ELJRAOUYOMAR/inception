FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
		curl \
		ca-certificates \
	&& apt-get clean \
	&& rm -rf /var/lib/apt/lists/*

# Download Portainer CE binary
RUN curl -L https://github.com/portainer/portainer/releases/download/2.21.4/portainer-2.21.4-linux-amd64.tar.gz \
		-o /tmp/portainer.tar.gz \
	&& tar xf /tmp/portainer.tar.gz -C /opt/ \
	&& rm /tmp/portainer.tar.gz

EXPOSE 9443

VOLUME /data

CMD ["/opt/portainer/portainer", "--bind-https", ":9443", "--tunnel-port", "8000"]
