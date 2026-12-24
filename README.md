_This project has been created as part of the 42 curriculum by martinmorente_dev._
 
# Inception
 
## Description
 
**Inception** is a System Administration project whose goal is to deepen the
understanding of Docker and container orchestration by building, from scratch,
a small but complete web infrastructure using `docker compose`.
 
The infrastructure is composed of three mandatory services, each running in
its own dedicated container, built from a custom Dockerfile:
 
- **NGINX** — the single entry point of the infrastructure, serving HTTPS
  traffic only, with TLSv1.2/TLSv1.3.
- **WordPress + php-fpm** — the website itself, without any embedded web
  server (NGINX reverse-proxies PHP requests to it).
- **MariaDB** — the database engine backing the WordPress installation.
 
All three containers communicate over a dedicated Docker network, persist
their data in named Docker volumes (bind-mounted to the host under
`/home/mmorente/data/`), and are configured to restart automatically in case
of a crash. Sensitive values (passwords) are never hardcoded: they are
injected through environment variables (`.env`) and Docker secrets.
 
## Project description
 
### Docker usage and sources
 
The project is organized as follows:
 
```
.
├── Makefile
├── secrets/
│   ├── db_password.txt
│   ├── db_root_password.txt
│   ├── wp_admin_password.txt
│   └── wp_user_password.txt
└── srcs/
    ├── docker-compose.yml
    ├── .env
    └── requirements/
        ├── nginx/
        │   ├── Dockerfile
        │   ├── conf/nginx.conf
        │   └── tools/entrypoint.sh
        ├── wordpress/
        │   ├── Dockerfile
        │   ├── conf/www.conf
        │   └── tools/entrypoint.sh
        └── mariadb/
            ├── Dockerfile
            ├── conf/mariadb.cnf
            └── tools/entrypoint.sh
```
 
This mirrors the structure requested in the subject: a top-level `Makefile`
that drives everything, a `secrets/` folder holding locally-ignored
credential files, and a `srcs/` folder holding the `docker-compose.yml` plus
one sub-folder per service under `requirements/`, each with its own
`Dockerfile`, configuration files and entrypoint script.
 
### Main design choices
 
- Each service's image is built **only** from a minimal, pinned version of
  Alpine or Debian (never `latest`), and no ready-made images are pulled from
  Docker Hub for the services themselves.
- Every container's `ENTRYPOINT` ends by `exec`-ing its main process in the
  foreground (`nginx -g "daemon off;"`, `mariadbd ...`, `php-fpm84 -F`), so
  that process becomes PID 1 and receives signals correctly — no hacky
  patches such as `tail -f`, `sleep infinity` or a bare shell are used.
- `restart: unless-stopped` is set on every service so containers recover
  automatically from a crash.
- Hardening flags (`cap_drop: ALL` with a minimal `cap_add`,
  `no-new-privileges`, a non-root `user` for NGINX, `read_only` filesystem
  with scoped `tmpfs` mounts) are applied where practical.
 
### Virtual Machines vs Docker
 
A **Virtual Machine** virtualizes an entire computer, including its own
kernel, running on top of a hypervisor. This gives strong isolation but comes
with a heavier footprint (each VM needs its own OS, memory and boot time).
 
A **Docker container** instead shares the host's kernel and only packages
the application plus its dependencies. This makes containers much lighter and
faster to start, at the cost of slightly weaker isolation than a full VM.
Inception precisely demonstrates this: three "services" that would otherwise
require three separate VMs now run as three lightweight containers on a
single VM.
 
### Secrets vs Environment Variables
 
**Environment variables** (declared in `.env`) are convenient for
non-sensitive configuration (domain name, database name, usernames), but they
end up visible in `docker inspect`, in process listings, and potentially in
logs.
 
**Docker secrets** are the recommended mechanism for actual credentials
(passwords): they are mounted as files under `/run/secrets/<name>` inside the
container, are not exposed through `docker inspect`, and never need to be
passed as plain environment variables. This project uses `*_PASSWORD_FILE`
style variables so that services read the password straight from the secret
file instead of receiving it as a plain variable.
 
### Docker Network vs Host Network
 
Using **`network: host`** would make a container share the host's network
namespace entirely, removing network isolation and exposing all of the
host's ports directly — this is explicitly forbidden by the subject.
 
A **user-defined Docker network** (as used here, `inception`) keeps each
container in its own isolated network namespace while still letting
containers reach each other by **service name**, thanks to Docker's internal
DNS. This is both safer (no unintended port exposure) and more convenient
(stable hostnames instead of fragile IP addresses).
 
### Docker Volumes vs Bind Mounts
 
A **bind mount** maps an arbitrary path on the host directly into the
container; the host's directory structure and permissions leak into the
container, and nothing prevents the path from going missing or being owned
by the wrong user.
 
A **Docker named volume** is managed entirely by the Docker engine: it has
its own lifecycle (created, listed and removed via `docker volume`), and its
storage location on the host is an implementation detail. This project
configures both named volumes (`db_data` and `db_wordpress`) with the
`local` driver and `driver_opts` pointing at `/home/mmorente/data/`, so the
data is still physically stored at a predictable path while remaining,
technically, Docker-managed named volumes rather than plain bind mounts —
exactly as required by the subject.
 
## Instructions
 
### Prerequisites
 
- A Linux Virtual Machine with Docker and Docker Compose installed.
- `make`.
- An entry in your `/etc/hosts` (or local DNS) pointing `mmorente.42.fr` to
  the VM's IP address.
 
### Setup
 
1. Clone this repository.
2. Create the `secrets/` folder at the repository root with the following
   files (ignored by git): `db_password.txt`, `db_root_password.txt`,
   `wp_admin_password.txt`, `wp_user_password.txt`.
3. Create `srcs/.env` with the required variables (`DOMAIN_NAME`, `DB_NAME`,
   `MARIADB_USER`, `WP_ADMIN_USER`, `WP_ADMIN_EMAIL`, `WP_USER`,
   `WP_USER_EMAIL`...).
 
### Build and run
 
```bash
make          # builds every image and starts the whole stack
make down     # stops and removes the containers
make clean    # stops everything and removes volumes + dangling resources
make fclean   # clean + removes the project's own images
make re       # fclean + all
```
 
Once running, the site is reachable at `https://mmorente.42.fr` (HTTPS only,
port 443). Port 80 (HTTP) is intentionally not exposed.
 
See `USER_DOC.md` for day-to-day usage and `DEV_DOC.md` for development
details.
 
## Resources
 
- [Docker documentation](https://docs.docker.com/)
- [Docker Compose documentation](https://docs.docker.com/compose/)
- [NGINX documentation](https://nginx.org/en/docs/)
- [WordPress Codex / Developer resources](https://developer.wordpress.org/)
- [MariaDB documentation](https://mariadb.com/kb/en/documentation/)
- [WP-CLI documentation](https://wp-cli.org/)
- 42's own Inception subject PDF.
 
### AI usage
 
AI (Claude, Anthropic) was used throughout this project as a learning and
debugging aid, never as a code-generation shortcut copy-pasted without
understanding:
 
- **Conceptual questions**: clarifying how Docker networks, named volumes,
  PID 1 and container restart policies work, and the security trade-offs of
  `security_opt`, `cap_drop`/`cap_add`, and read-only filesystems.
- **Debugging crash loops**: interpreting `docker logs` output and container
  exit codes to diagnose real issues such as a missing `exec` in an
  entrypoint script, a wrong `CMD` (client binary instead of the daemon), a
  misplaced `build.args` key in `docker-compose.yml`, and a database that was
  not actually listening on its TCP port.
  Every fix was tested and the log output re-verified before moving to the
  next issue, so each change is fully understood by the author.
- **Documentation structure**: getting guidance on how to organize this
  README and the required `USER_DOC.md` / `DEV_DOC.md` files against the
  subject's checklist.
 
No AI-generated code was integrated without first being tested inside the
project's own containers and manually reviewed line by line.
 
