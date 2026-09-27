#!/usr/bin/env sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/../.." && pwd)
TF_DIR="$REPO_ROOT/terraform/envs/dev"
INVENTORY_FILE="$REPO_ROOT/ansible/inventory.ini"

AWS_REGION="${AWS_REGION:-eu-west-1}"
ANSIBLE_USER="${ANSIBLE_USER:-ubuntu}"
ANSIBLE_SSH_PRIVATE_KEY_FILE="${ANSIBLE_SSH_PRIVATE_KEY_FILE:-~/.ssh/id_ed25519}"

if ! command -v terraform >/dev/null 2>&1; then
  echo "Error: terraform is not installed or not in PATH." >&2
  exit 1
fi

INSTANCE_ID=$(terraform -chdir="$TF_DIR" output -raw instance_id)

if command -v aws >/dev/null 2>&1; then
  PUBLIC_IP=$(aws ec2 describe-instances \
    --region "$AWS_REGION" \
    --instance-ids "$INSTANCE_ID" \
    --query "Reservations[0].Instances[0].PublicIpAddress" \
    --output text)
else
  echo "Warning: aws CLI not found, falling back to Terraform state output." >&2
  PUBLIC_IP=$(terraform -chdir="$TF_DIR" output -raw instance_public_ip)
fi

if [ -z "$PUBLIC_IP" ] || [ "$PUBLIC_IP" = "None" ]; then
  echo "Error: no public IP found for instance $INSTANCE_ID." >&2
  echo "Check that the instance is running and has a public IP." >&2
  exit 1
fi

{
  echo '[aws_ec2]'
  echo "$PUBLIC_IP"
  for host in ${EXTRA_HOSTS:-}; do
    echo "$host"
  done
  cat <<EOF

[aws_ec2:vars]
ansible_user=$ANSIBLE_USER
ansible_python_interpreter=/usr/bin/python3
ansible_ssh_private_key_file=$ANSIBLE_SSH_PRIVATE_KEY_FILE
ansible_ssh_common_args='-o StrictHostKeyChecking=accept-new'
EOF
} > "$INVENTORY_FILE"

echo "Generated $INVENTORY_FILE"
echo "Instance ID: $INSTANCE_ID"
echo "Public IP: $PUBLIC_IP"
