
#!/bin/bash
set -e

APP_URL="http://localhost:8000/health"

for i in {1..12}; do
  if HEALTH=$(curl -fsS "$APP_URL"); then
    echo "$HEALTH"
    break
  fi
  echo "Waiting for Django app... ($i/12)"
  sleep 5
done

if [ -z "${HEALTH:-}" ]; then
  echo "Health check failed"
  exit 1
fi

DEPLOYED_VERSION=$(echo "$HEALTH" | sed -n 's/.*"sha": *"\([^"]*\)".*/\1/p')

if [ -z "$DEPLOYED_VERSION" ]; then
  echo "Health check failed: SHA missing"
  exit 1
fi

echo "Health check successful. Running SHA: $DEPLOYED_VERSION"
