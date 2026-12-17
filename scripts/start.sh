#!/bin/bash
set -euo pipefail

REGION="ap-south-1"
ACCOUNT="961602479542"
REPO="djangov2"
REGISTRY="${ACCOUNT}.dkr.ecr.${REGION}.amazonaws.com"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_VERSION_FILE="${SCRIPT_DIR}/../APP_VERSION"
ENV_FILE="/tmp/django-app.env"

if [ ! -f "$APP_VERSION_FILE" ]; then
    echo "APP_VERSION file not found: $APP_VERSION_FILE"
    exit 1
fi

APP_VERSION=$(tr -d '[:space:]' < "$APP_VERSION_FILE")

if [ -z "$APP_VERSION" ]; then
    echo "APP_VERSION is empty"
    exit 1
fi

IMAGE="$REGISTRY/$REPO:$APP_VERSION"

PARAMS=$(aws ssm get-parameters-by-path \
    --path "/techcake/app/" \
    --recursive \
    --with-decryption \
    --region "$REGION" \
    --output json)

echo "$PARAMS" | jq -r '
    .Parameters[]
    | select(.Name != "/techcake/app/APP_VERSION")
    | "\\(.Name | sub("^/techcake/app/"; ""))=\\(.Value)"
' > "$ENV_FILE"

chmod 600 "$ENV_FILE"

aws ecr get-login-password --region "$REGION" \
    | docker login --username AWS --password-stdin "$REGISTRY"

docker pull "$IMAGE"

docker rm -f django-app 2>/dev/null || true

docker run -d \
    --name django-app \
    --restart always \
    -p 8000:8000 \
    --env-file "$ENV_FILE" \
    --env APP_VERSION="$APP_VERSION" \
    "$IMAGE"

rm -f "$ENV_FILE"

echo "Application started with version: $APP_VERSION"
