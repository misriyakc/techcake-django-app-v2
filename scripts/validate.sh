#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_VERSION_FILE="$SCRIPT_DIR/../APP_VERSION"
APP_URL="http://localhost:8000/health"

if [ ! -f "$APP_VERSION_FILE" ]; then
    echo "APP_VERSION file not found"
    exit 1
fi

EXPECTED_VERSION=$(tr -d '[:space:]' < "$APP_VERSION_FILE")

if [ -z "$EXPECTED_VERSION" ]; then
    echo "Expected APP_VERSION is empty"
    exit 1
fi

HEALTH=""

for i in {1..12}; do
    if HEALTH=$(curl -fsS "$APP_URL"); then
        break
    fi

    echo "Waiting for Django app... ($i/12)"
    sleep 5
done

if [ -z "$HEALTH" ]; then
    echo "Health check failed"
    exit 1
fi

STATUS=$(echo "$HEALTH" | jq -r '.status // empty')
DEPLOYED_VERSION=$(echo "$HEALTH" | jq -r '.sha // empty')

if [ "$STATUS" != "ok" ]; then
    echo "Health status is not OK"
    exit 1
fi

if [ "$DEPLOYED_VERSION" != "$EXPECTED_VERSION" ]; then
    echo "Version mismatch!"
    echo "Expected: $EXPECTED_VERSION"
    echo "Running: $DEPLOYED_VERSION"
    exit 1
fi

echo "Health check successful. Running SHA: $DEPLOYED_VERSION"
echo "Intentional failure for rollback test"
exit 1

