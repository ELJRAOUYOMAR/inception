# User Documentation — Inception

## Services Overview

This stack provides the following services:

| Service       | Description                               | Access                              |
|--------------|-------------------------------------------|--------------------------------------|
| **WordPress** | Blog/CMS platform                        | `https://oel-jrao.42.fr`            |
| **MariaDB**   | Database for WordPress                   | Internal only (port 3306)           |
| **NGINX**     | HTTPS reverse proxy (TLS termination)    | Port 443 (only external entrypoint) |
| **Redis**     | WordPress object cache                   | Internal only (port 6379)           |
| **Adminer**   | Database web management UI               | `https://oel-jrao.42.fr/adminer`    |
| **FTP**       | File access to WordPress files           | `ftp://oel-jrao.42.fr:21`           |
| **Static Site**| Personal portfolio page                 | `https://oel-jrao.42.fr/static/`    |
| **Portainer** | Docker container management dashboard    | `https://localhost:9443`            |

---

## Starting and Stopping the Project

### Start
```bash
# Build and start all services
make

# Or just start (if already built)
make up
```

### Stop
```bash
# Stop all containers (data is preserved)
make down

# Stop without removing containers
make stop
```

### Restart
```bash
make restart
```

### Full Reset
```bash
# Remove everything: containers, images, volumes, host data
make fclean

# Rebuild from scratch
make re
```

---

## Accessing the Website

### WordPress
1. Open your browser and navigate to: `https://oel-jrao.42.fr`
2. Accept the self-signed certificate warning
3. The WordPress site should load

### WordPress Admin Panel
1. Go to: `https://oel-jrao.42.fr/wp-admin`
2. Log in with the admin credentials (see below)

### Adminer (Database Management)
1. Go to: `https://oel-jrao.42.fr/adminer`
2. Server: `mariadb`
3. Username: see `.env` file (`MYSQL_USER`)
4. Password: see `secrets/db_password.txt`
5. Database: see `.env` file (`MYSQL_DATABASE`)

---

## Credential Management

Credentials are stored in two places:

### Environment Variables (`srcs/.env`)
Contains **non-sensitive** configuration:
- Domain name
- Database name, username
- WordPress usernames, emails, site title

### Docker Secrets (`secrets/`)
Contains **sensitive** passwords:

| File                    | Content                  |
|------------------------|--------------------------|
| `credentials.txt`      | WordPress admin password |
| `db_password.txt`       | MariaDB user password    |
| `db_root_password.txt`  | MariaDB root password    |
| `ftp_password.txt`      | FTP user password        |

> **Important:** The `secrets/` directory and `srcs/.env` are git-ignored. Never commit them.

---

## Checking Service Health

### Quick Status
```bash
make status
```
This shows all containers with their status (healthy/unhealthy/running).

### View Logs
```bash
# All services
make logs

# Specific service
docker logs nginx
docker logs wordpress
docker logs mariadb
```

### Manual Health Checks

```bash
# Test HTTPS
curl -k https://oel-jrao.42.fr

# Test MariaDB
docker exec mariadb mariadb-admin ping --silent

# Test Redis
docker exec redis redis-cli ping

# Check WordPress users
docker exec wordpress wp user list --allow-root --path=/var/www/html
```
