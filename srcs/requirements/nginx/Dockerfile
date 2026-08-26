FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
        nginx \
        openssl \
    &&  apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Generate self-signed SSL certificate
RUN mkdir -p /etc/nginx/ssl \
    && openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -subj "/C=MA/ST=Rabat/L=Rabat/O=42/OU=42/CN=oel-jrao.42.fr" \
        -keyout /etc/nginx/ssl/nginx.key \
        -out /etc/nginx/ssl/nginx.crt

# Copy nginx configuration file
# COPY conf/nginx.conf /etc/nginx/conf.d/default.conf
COPY ./conf/nginx.conf /etc/nginx/sites-available/default
# Copy HTML files to the web root
# COPY ./html /var/www/html


# remove default sites
RUN rm -rf /etc/nginx/sites-enabled/default \
    && ln -s /etc/nginx/sites-available/default /etc/nginx/sites-enabled/default


EXPOSE 443

# Start Nginx in the foreground (PID 1 best practice)
# nginx exits -> PID 1 exits -> container stops
CMD ["nginx", "-g", "daemon off;"]





# RUN → executed during image BUILD
# CMD → executed when container STARTS