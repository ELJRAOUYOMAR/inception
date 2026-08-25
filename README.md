*This project has been created as part of the 42 curriculum by oel-jrao.*

# Inception

## Description

Inception is a system administration project that uses Docker to virtualize a complete web
infrastructure inside a virtual machine. The project demonstrates containerization concepts
by building a multi-service stack from custom Docker images based on Debian Bookworm.

The infrastructure consists of:
- **NGINX** — Reverse proxy and TLS termination (only entrypoint, port 443)
- **WordPress + php-fpm** — Content management system
- **MariaDB** — Relational database for WordPress
- **Redis** — Object cache for WordPress performance (bonus)
- **vsftpd** — FTP server for file access (bonus)
- **Adminer** — Database management web UI (bonus)
- **Static Site** — Personal portfolio page served via Python (bonus)
- **Portainer** — Docker container management dashboard (bonus)

All services are orchestrated with Docker Compose, use Docker secrets for credential
management, and persist data through Docker named volumes.

---

## Instructions

### Prerequisites
- Docker and Docker Compose installed
- A virtual machine (recommended for the 42 evaluation)
- `sudo` privileges (for host directory creation)

### Quick Start

```bash
# 1. Add domain to /etc/hosts
echo "127.0.0.1 oel-jrao.42.fr" | sudo tee -a /etc/hosts

# 2. Build and start all services
make

# 3. Access the website
# WordPress:  https://oel-jrao.42.fr
# Adminer:    https://oel-jrao.42.fr/adminer
# Static:     https://oel-jrao.42.fr/static/
# Portainer:  https://localhost:9443
```

### Makefile Commands

| Command      | Description                                          |
|-------------|------------------------------------------------------|
| `make`       | Set up host dirs, build images, and start containers |
| `make build` | Build all Docker images                              |
| `make up`    | Start all containers                                 |
| `make down`  | Stop all containers                                  |
| `make clean` | Stop containers and remove volumes                   |
| `make fclean`| Full cleanup: images, volumes, host data             |
| `make re`    | Full cleanup then rebuild                            |
| `make status`| Show container status                                |
| `make logs`  | View container logs                                  |

---

## Resources

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Specification](https://docs.docker.com/compose/compose-file/)
- [WordPress CLI Handbook](https://developer.wordpress.org/cli/commands/)
- [NGINX Documentation](https://nginx.org/en/docs/)
- [MariaDB Knowledge Base](https://mariadb.com/kb/en/)
- [Redis Documentation](https://redis.io/docs/)
- [Portainer CE Documentation](https://docs.portainer.io/)

### AI Usage Disclosure

AI tools were used during this project for:
- Generating initial boilerplate configurations (NGINX, php-fpm, vsftpd)
- Debugging container networking and startup sequence issues
- Writing documentation templates

All AI-generated content was reviewed, tested, and adapted to meet the specific
requirements of this project. The architecture decisions, debugging, and final
implementations were done manually with understanding of each component.

---

## Project Description

### Why Docker?

Docker enables us to package each service (NGINX, WordPress, MariaDB, etc.) into
isolated containers that share the host OS kernel but run independently. This provides:
- **Reproducibility** — Identical environments across development and production
- **Isolation** — Each service runs in its own namespace
- **Efficiency** — Containers start in seconds vs. minutes for VMs
- **Scalability** — Services can be scaled independently

### Virtual Machines vs Docker

| Aspect           | Virtual Machine                          | Docker Container                        |
|-----------------|------------------------------------------|-----------------------------------------|
| **Isolation**    | Full OS-level isolation (hypervisor)     | Process-level isolation (namespaces)    |
| **Overhead**     | Heavy — each VM runs a full OS kernel   | Lightweight — shares host kernel        |
| **Startup Time** | Minutes                                  | Seconds                                |
| **Resource Use** | GBs of RAM per VM                        | MBs of RAM per container               |
| **Portability**  | Large VM images                          | Small, layered images                  |
| **Use Case**     | Running different OS types               | Microservices, CI/CD, development      |

> **In this project**, we use Docker containers inside a VM — gaining both the security
> boundary of a VM and the efficiency of containers.

### Secrets vs Environment Variables

| Aspect          | Environment Variables                   | Docker Secrets                           |
|----------------|------------------------------------------|------------------------------------------|
| **Storage**     | Plaintext in `.env` or compose file     | Encrypted at rest, tmpfs in container    |
| **Visibility**  | Visible via `docker inspect`, `/proc`   | Only accessible inside the container     |
| **Scope**       | Any process in the container            | Mounted at `/run/secrets/` (file-based)  |
| **Use Case**    | Non-sensitive config (domain, db name)  | Passwords, API keys, certificates       |
| **Security**    | Low — easily leaked in logs/inspect     | High — file-based, never in image layers |

> **In this project**, non-sensitive configuration (domain name, database name, usernames)
> uses environment variables. All passwords and credentials use Docker secrets.

### Docker Network vs Host Network

| Aspect              | Docker Bridge Network                 | Host Network                           |
|--------------------|---------------------------------------|----------------------------------------|
| **Isolation**       | Containers have their own network     | Container shares host network stack    |
| **Port Mapping**    | Explicit port mapping required        | Direct access to host ports            |
| **DNS Resolution**  | Containers resolve by service name    | No container DNS — use localhost       |
| **Security**        | Network-level isolation               | No isolation — all ports exposed       |
| **Use Case**        | Multi-container apps (microservices)  | Performance-critical single containers |

> **In this project**, we use a custom bridge network (`inception`) so containers
> communicate by service name (e.g., `wordpress` can reach `mariadb` directly)
> while remaining isolated from the host network. The subject explicitly forbids
> `network: host`.

### Docker Volumes vs Bind Mounts

| Aspect              | Docker Named Volumes                  | Bind Mounts                            |
|--------------------|---------------------------------------|----------------------------------------|
| **Management**      | Managed by Docker                     | Managed by the user                    |
| **Location**        | Docker's storage directory            | Any path on the host                   |
| **Portability**     | Easy to backup, migrate               | Tied to host filesystem structure      |
| **Performance**     | Optimized by Docker                   | Direct filesystem access               |
| **Initialization**  | Can pre-populate from container       | Overwrites container content           |
| **Use Case**        | Persistent data for containers        | Development (live code reloading)      |

> **In this project**, we use named volumes with the `local` driver configured to store
> data at `/home/oel-jrao/data/`. Named volumes are required by the subject (bind mounts
> are explicitly forbidden for the database and WordPress volumes).
