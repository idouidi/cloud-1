#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BOOTSTRAP_DIR="$ROOT_DIR/terraform/envs/bootstrap"
DEV_DIR="$ROOT_DIR/terraform/envs/dev"
AWS_PROFILE="${AWS_PROFILE:-default}"
export AWS_PROFILE
BOOTSTRAP_PLAN=".terraform/cloud1-bootstrap.tfplan"
DEV_PLAN=".terraform/cloud1-dev.tfplan"

check_tfvars() {
  test -s "$DEV_DIR/terraform.tfvars" || {
    echo "Missing $DEV_DIR/terraform.tfvars" >&2
    exit 1
  }
}

check_app_env() {
  test -s "$ROOT_DIR/Inception/srcs/.env" || {
    echo "Missing $ROOT_DIR/Inception/srcs/.env" >&2
    exit 1
  }
}

bootstrap_plan() {
  terraform -chdir="$BOOTSTRAP_DIR" init
  terraform -chdir="$BOOTSTRAP_DIR" plan \
    -out="$BOOTSTRAP_PLAN"
}

bootstrap_apply() {
  terraform -chdir="$BOOTSTRAP_DIR" apply "$BOOTSTRAP_PLAN"
}

infra_init() {
  local bucket
  bucket="cloud-1-terraform-$(aws sts get-caller-identity --query Account --output text)"
  terraform -chdir="$DEV_DIR" init -reconfigure \
    -backend-config="bucket=$bucket"
}

infra_plan() {
  check_tfvars
  infra_init
  local my_ip_cidr ssh_public_key private_key
  private_key="${ANSIBLE_SSH_PRIVATE_KEY_FILE:-$HOME/.ssh/id_ed25519}"
  my_ip_cidr="$("$DEV_DIR/scripts/get-my-ip-cidr.sh")"
  ssh_public_key="$(cat "${private_key}.pub")"
  terraform -chdir="$DEV_DIR" plan \
    -var="my_ip_cidr=$my_ip_cidr" \
    -var="ssh_public_key=$ssh_public_key" \
    -out="$DEV_PLAN"
}

infra_apply() {
  terraform -chdir="$DEV_DIR" apply "$DEV_PLAN"
}

deploy() {
  check_app_env
  local public_ip env_file
  public_ip="$(terraform -chdir="$DEV_DIR" output -raw instance_public_ip)"
  env_file="$ROOT_DIR/Inception/srcs/.env"
  if ! grep -qx "DOMAIN_NAME=$public_ip" "$env_file"; then
    sed -i "s/^DOMAIN_NAME=.*/DOMAIN_NAME=$public_ip/" "$env_file"
    echo "WordPress URL updated to https://$public_ip/"
  fi
  "$ROOT_DIR/ansible/scripts/generate_inventory.sh"
  ansible-playbook -i "$ROOT_DIR/ansible/inventory.ini" "$ROOT_DIR/ansible/site.yml"
}

reboot_test() {
  local instance_id
  instance_id="$(terraform -chdir="$DEV_DIR" output -raw instance_id)"
  aws --region "${AWS_REGION:-eu-west-1}" ec2 reboot-instances \
    --instance-ids "$instance_id" >/dev/null
  echo "Reboot requested for $instance_id."
}

container_shell() {
  local public_ip
  public_ip="$(terraform -chdir="$DEV_DIR" output -raw instance_public_ip)"
  ssh -tt -i "${ANSIBLE_SSH_PRIVATE_KEY_FILE:-$HOME/.ssh/id_ed25519}" \
    -o StrictHostKeyChecking=accept-new "${ANSIBLE_USER:-ubuntu}@$public_ip" \
    "sudo docker exec -it inception-$1-1 sh"
}

db_shell() { container_shell mariadb; }
wp_shell() { container_shell wordpress; }
nginx_shell() { container_shell nginx; }

restart_container() {
  case "${1:-}" in
    mariadb|wordpress|phpmyadmin|nginx) ;;
    *) echo "Use SERVICE=mariadb, wordpress, phpmyadmin or nginx." >&2; return 2 ;;
  esac
  local public_ip
  public_ip="$(terraform -chdir="$DEV_DIR" output -raw instance_public_ip)"
  ssh -tt -i "${ANSIBLE_SSH_PRIVATE_KEY_FILE:-$HOME/.ssh/id_ed25519}" \
    -o StrictHostKeyChecking=accept-new "${ANSIBLE_USER:-ubuntu}@$public_ip" \
    "sudo docker restart inception-$1-1"
}

destroy() {
  check_tfvars
  infra_init
  local my_ip_cidr ssh_public_key private_key
  private_key="${ANSIBLE_SSH_PRIVATE_KEY_FILE:-$HOME/.ssh/id_ed25519}"
  my_ip_cidr="$("$DEV_DIR/scripts/get-my-ip-cidr.sh")"
  ssh_public_key="$(cat "${private_key}.pub")"
  terraform -chdir="$DEV_DIR" destroy \
    -var="my_ip_cidr=$my_ip_cidr" \
    -var="ssh_public_key=$ssh_public_key"
}

case "${1:-help}" in
  bootstrap-plan) bootstrap_plan ;;
  bootstrap-apply) bootstrap_apply ;;
  infra-plan) infra_plan ;;
  infra-apply) infra_apply ;;
  deploy) deploy ;;
  reboot-test) reboot_test ;;
  db-shell) db_shell ;;
  wp-shell) wp_shell ;;
  nginx-shell) nginx_shell ;;
  restart) restart_container "${2:-}" ;;
  destroy) destroy ;;
  help|-h|--help) echo "Run make help." ;;
  *) echo "Unknown command: ${1:-}" >&2; exit 2 ;;
esac
