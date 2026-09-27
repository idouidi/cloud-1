FROM python:3.13-slim-bookworm

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates curl gnupg make openssh-client unzip \
    && mkdir -p /etc/apt/keyrings \
    && curl -fsSL https://apt.releases.hashicorp.com/gpg \
        | gpg --dearmor -o /etc/apt/keyrings/hashicorp.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/hashicorp.gpg] https://apt.releases.hashicorp.com bookworm main" \
        > /etc/apt/sources.list.d/hashicorp.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends terraform \
    && arch="$(dpkg --print-architecture)" \
    && case "$arch" in \
        amd64) aws_arch=x86_64 ;; \
        arm64) aws_arch=aarch64 ;; \
        *) echo "Unsupported architecture: $arch" >&2; exit 1 ;; \
       esac \
    && curl -fsSLo /tmp/awscliv2.zip \
        "https://awscli.amazonaws.com/awscli-exe-linux-${aws_arch}.zip" \
    && unzip -q /tmp/awscliv2.zip -d /tmp \
    && /tmp/aws/install \
    && rm -rf /tmp/aws /tmp/awscliv2.zip /var/lib/apt/lists/*

COPY ansible/requirements.txt /tmp/ansible-requirements.txt
RUN pip install --no-cache-dir -r /tmp/ansible-requirements.txt \
    && rm /tmp/ansible-requirements.txt \
    && mkdir -p /home/cloud1 \
        /home/cloud1/data \
        /workspace/terraform/envs/bootstrap/.terraform \
        /workspace/terraform/envs/dev/.terraform \
    && chmod 1777 \
        /home/cloud1/data \
        /workspace/terraform/envs/bootstrap/.terraform \
        /workspace/terraform/envs/dev/.terraform

WORKDIR /workspace
