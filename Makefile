.PHONY: help up ps logs down setup tools-down tools-shell aws-configure ssh-keygen ssh-public-key bootstrap-plan bootstrap-apply infra-plan infra-apply deploy reboot-test db-shell wp-shell nginx-shell restart destroy

AWS_PROFILE ?= default
AWS_REGION ?= eu-west-1
ANSIBLE_SSH_PRIVATE_KEY_FILE ?= /home/cloud1/data/user/.ssh/id_ed25519
CONTAINER_USERNS ?= $(shell docker --version 2>/dev/null | grep -qi podman && printf keep-id || printf host)
LOCAL_UID := $(shell id -u)
LOCAL_GID := $(shell id -g)

export AWS_PROFILE AWS_REGION ANSIBLE_SSH_PRIVATE_KEY_FILE CONTAINER_USERNS LOCAL_UID LOCAL_GID

TOOLS_COMPOSE = docker compose -f compose.tools.yml

help:
	@printf '%s\n' \
		'Usage: make <target> [AWS_PROFILE=profile]' \
		'' \
		'Local stack:' \
		'  up               Build and start the stack' \
		'  ps               Show container status' \
		'  logs             Follow container logs' \
		'  down             Stop and remove containers' \
		'' \
		'Cloud tools and deployment:' \
		'  setup            Build and start the AWS/Terraform/Ansible container' \
		'  tools-down       Stop the tools container' \
		'  tools-shell      Open a shell in the tools container' \
		'  aws-configure    Configure AWS credentials in the tools container' \
		'  ssh-keygen       Create an SSH key in the tools container' \
		'  ssh-public-key   Show the public SSH key for Terraform' \
		'  bootstrap-plan   Plan the S3 state bucket' \
		'  bootstrap-apply  Apply the bootstrap plan' \
		'  infra-plan       Plan the AWS infrastructure' \
		'  infra-apply      Apply the infrastructure plan' \
		'  deploy           Deploy the application with Ansible' \
		'  reboot-test      Reboot the EC2 instance' \
		'  db-shell         Enter the MariaDB container on EC2' \
		'  wp-shell         Enter the WordPress container on EC2' \
		'  nginx-shell      Enter the Nginx container on EC2' \
		'  restart          Restart one EC2 container: make restart SERVICE=wordpress' \
		'  destroy          Destroy the EC2 infrastructure (keeps the state bucket)' \
		'' \
		'  help             Show this help'

up ps logs down:
	$(MAKE) -C Inception $@

setup:
	$(TOOLS_COMPOSE) up -d --build

tools-down:
	$(TOOLS_COMPOSE) down

tools-shell: setup
	$(TOOLS_COMPOSE) exec tools sh

aws-configure: setup
	$(TOOLS_COMPOSE) exec tools aws configure

ssh-keygen: setup
	$(TOOLS_COMPOSE) exec -T tools sh -c 'test -f "$$HOME/.ssh/id_ed25519" || ssh-keygen -q -t ed25519 -N "" -f "$$HOME/.ssh/id_ed25519"'

ssh-public-key: ssh-keygen
	$(TOOLS_COMPOSE) exec -T tools cat /home/cloud1/data/user/.ssh/id_ed25519.pub

bootstrap-plan bootstrap-apply infra-plan infra-apply deploy reboot-test: setup
	$(TOOLS_COMPOSE) exec -T tools ./scripts/cloud.sh $@

db-shell wp-shell nginx-shell: setup
	$(TOOLS_COMPOSE) exec tools ./scripts/cloud.sh $@

restart:
	@case "$(SERVICE)" in mariadb|wordpress|phpmyadmin|nginx) ;; *) echo 'Usage: make restart SERVICE=wordpress' >&2; exit 2;; esac
	$(TOOLS_COMPOSE) exec -T tools ./scripts/cloud.sh restart $(SERVICE)

infra-plan: ssh-keygen

destroy: setup ssh-keygen
	$(TOOLS_COMPOSE) exec tools ./scripts/cloud.sh $@
