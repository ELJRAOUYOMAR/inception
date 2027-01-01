# Developer Documentation — Inception

## Setting Up the Environment from Scratch

### Prerequisites

1. **Docker** (v20.10+) and **Docker Compose** (v2+)
   ```bash
   sudo apt-get install docker.io docker-compose-v2
   sudo usermod -aG docker $USER
   ```

2. **Domain name resolution**
   ```bash
   echo "127.0.0.1 oel-jrao.42.fr" | sudo tee -a /etc/hosts
   ```

3. **Host data directories** (created automatically by `make`)
   ```bash
   sudo mkdir -p /home/oel-jrao/data/wordpress /home/oel-jrao/data/mariadb
   ```

### Configuration Files

| File                  | Purpose                        | Sensitive? |
|----------------------|--------------------------------|------------|
| `srcs/.env`           | Environment variables          | Partially  |
| `secrets/credentials.txt` | WP admin password         | Yes        |
| `secrets/db_password.txt` | MariaDB user password     | Yes        |
| `secrets/db_root_password.txt` | MariaDB root password | Yes        |
| `secrets/ftp_password.txt` | FTP user password         | Yes        |

### Creating Secrets

If setting up for the first time, create the secrets directory and files:

```bash
mkdir -p secrets
echo "YourWpAdminPassword" > secrets/credentials.txt
echo "YourDbUserPassword" > secrets/db_password.txt
echo "YourDbRootPassword" > secrets/db_root_password.txt
echo "YourFtpPassword" > secrets/ftp_password.txt
```

---

## Build and Launch

### Using the Makefile

```bash
# Full build and launch (recommended)
make

# Step by step:
make setup    # Create host directories
make build    # Build Docker images
make up       # Start containers
```

### Using Docker Compose Directly

```bash
# Build
docker compose -f srcs/docker-compose.yml --env-file srcs/.env build

# Start
docker compose -f srcs/docker-compose.yml --env-file srcs/.env up -d

# Stop
docker compose -f srcs/docker-compose.yml --env-file srcs/.env down
```

---

## Container and Volume Management

### Container Commands

```bash
# List running containers
docker compose -f srcs/docker-compose.yml ps

# View logs for a specific service
docker logs <container_name>          # e.g., docker logs wordpress
docker logs -f <container_name>       # Follow logs in real time

# Execute a command inside a container
docker exec -it wordpress bash
docker exec -it mariadb bash

# Restart a specific service
docker compose -f srcs/docker-compose.yml --env-file srcs/.env restart wordpress
```

### Volume Commands

```bash
# List all volumes
docker volume ls

# Inspect a volume
docker volume inspect srcs_wordpress_data
docker volume inspect srcs_mariadb_data

# Remove volumes (WARNING: destroys data!)
docker compose -f srcs/docker-compose.yml --env-file srcs/.env down -v
```

### Image Commands

```bash
# List built images
docker images | grep -E "nginx|wordpress|mariadb|redis|ftp|adminer|static-site|portainer"

# Remove all project images
docker compose -f srcs/docker-compose.yml --env-file srcs/.env down --rmi all
```

---

## Data Storage and Persistence

### Where Data Lives

| Data              | Container Path        | Host Path                          | Volume Name            |
|------------------|-----------------------|------------------------------------|------------------------|
| WordPress files   | `/var/www/html`       | `/home/oel-jrao/data/wordpress`    | `srcs_wordpress_data`  |
| MariaDB database  | `/var/lib/mysql`      | `/home/oel-jrao/data/mariadb`      | `srcs_mariadb_data`    |
| Portainer data    | `/data`               | Docker-managed volume              | `srcs_portainer_data`  |

### How Persistence Works

- **Named volumes** with the `local` driver are used (not bind mounts)
- The `driver_opts` in `docker-compose.yml` maps the named volume to a specific host path
- Data survives container restarts, rebuilds, and `make down`
- Data is **only** destroyed by `make fclean` or `docker volume rm`

### Backup and Restore

```bash
# Backup MariaDB
docker exec mariadb mariadb-dump -u root -p"$(cat secrets/db_root_password.txt)" wordpress_db > backup.sql

# Restore MariaDB
docker exec -i mariadb mariadb -u root -p"$(cat secrets/db_root_password.txt)" wordpress_db < backup.sql

# Backup WordPress files
sudo tar czf wp-files-backup.tar.gz /home/oel-jrao/data/wordpress/
```

---

## Architecture

```
Internet (port 443)
        │
        ▼
   ┌─────────┐
   │  NGINX   │ ← TLSv1.2/1.3 termination
   │ (port443)│
   └────┬─────┘
        │ FastCGI :9000           ┌──────────┐
        ├────────────────────────►│ WordPress │
        │                         │ + php-fpm │
        │ /adminer                └─────┬─────┘
        ├──► Adminer (:8080)            │
        │                              ├──► MariaDB (:3306)
        │ /static/                      │
        └──► Static Site (:8080)        └──► Redis (:6379)

   Portainer (:9443) ◄── Docker Socket
   FTP (:21) ◄── WordPress Volume
```

### Startup Order

1. **Redis** — starts independently
2. **MariaDB** — starts independently, healthcheck waits for DB ready
3. **WordPress** — waits for MariaDB (healthy) + Redis (healthy)
4. **NGINX** — waits for WordPress (healthy)
5. **FTP** — waits for WordPress (healthy)
6. **Adminer** — waits for MariaDB (healthy)
7. **Static Site** — starts independently
8. **Portainer** — starts independently
