#!/bin/bash
set -euo pipefail

dnf install -y docker jq

systemctl enable docker
systemctl start docker

if ! command -v aws >/dev/null 2>&1; then
    echo "AWS CLI is not installed"
    exit 1
fi

echo "Docker and required tools are ready."
