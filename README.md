# Cloud-1

Automated deployment of a containerized WordPress stack on AWS.

Cloud-1 takes the **Inception** stack (Nginx + WordPress + MariaDB + phpMyAdmin, each in its own hand-built Docker image) and deploys it to an EC2 instance. **Terraform** provisions the infrastructure and **Ansible** sets up the server. Every command runs from a single `make` interface. The only local requirement is Docker: AWS CLI, Terraform and Ansible all run inside a dedicated tools container.

---

## Architecture

![alt text](image.png)

- **Nginx** is the only public entry point (port 443, TLS 1.2/1.3). It serves WordPress through PHP-FPM and proxies `/phpmyadmin/` to phpMyAdmin.
- **WordPress** runs on PHP-FPM 8.4. WP-CLI installs and configures it on first start.
- **MariaDB** is reachable only on the internal Docker network.
- **phpMyAdmin** is available at `https://<ip>/phpmyadmin/`.
- Data lives in bind-mounted volumes under `/opt/cloud-1/data`, so it survives container restarts and instance reboots. Every container uses `restart: unless-stopped`.

## Tech stack

| Layer            | Tooling                                                        |
| ---------------- | -------------------------------------------------------------- |
| Infrastructure   | Terraform (AWS provider ~> 6.0), remote state on S3 with native lockfile |
| Configuration    | Ansible (`ansible-core` 2.21) with one role per service         |
| Runtime          | Docker Engine + Docker Compose plugin on Ubuntu 24.04 LTS      |
| Images           | Custom images built from Alpine 3.23 (no prebuilt service images) |
| Tooling          | A tools container with AWS CLI v2, Terraform and Ansible       |

## Prerequisites

- Docker with the Compose plugin (Podman works too and is detected automatically)
- An AWS account with an access key that can manage EC2, VPC and S3
- GNU Make

## Make targets

| Target                         | Description                                          |
| ------------------------------ | ---------------------------------------------------- |
| `make help`                    | List every target                                    |
| **Local stack**                |                                                      |
| `make up` / `down`             | Build and start, or stop, the stack on your machine  |
| `make ps` / `logs`             | Show container status, or follow the logs            |
| **Cloud**                      |                                                      |
| `make setup` / `tools-down`    | Start or stop the tools container                    |
| `make tools-shell`             | Open a shell in the tools container                  |
| `make bootstrap-plan` / `-apply` | Create the S3 state bucket                         |
| `make infra-plan` / `-apply`   | Provision the AWS infrastructure                     |
| `make deploy`                  | Deploy or update the stack with Ansible              |
| `make reboot-test`             | Reboot the instance to check that the stack comes back on its own |
| `make db-shell` / `wp-shell` / `nginx-shell` | Open a shell in a remote container     |
| `make restart SERVICE=<name>`  | Restart one remote container (`mariadb`, `wordpress`, `phpmyadmin`, `nginx`) |
| `make destroy`                 | Destroy the infrastructure (the state bucket is kept) |

Set `AWS_PROFILE=<profile>` or `AWS_REGION=<region>` on any target to override the defaults (`default`, `eu-west-1`).
