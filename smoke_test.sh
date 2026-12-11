#!/usr/bin/env bash
set -euo pipefail

APP_URL="${1:-${APP_URL:-http://127.0.0.1:3000}}"
MAX_RETRIES="${MAX_RETRIES:-15}"
RETRY_DELAY="${RETRY_DELAY:-1}"

echo "=== Smoke Test started at $(date -u +"%Y-%m-%dT%H:%M:%SZ") ==="
echo "Target URL: ${APP_URL}"

attempt=1
until curl -fsS "${APP_URL}/health" > /dev/null 2>&1; do
  if [ "${attempt}" -ge "${MAX_RETRIES}" ]; then
    echo "ERROR: Service did not become healthy after ${MAX_RETRIES} attempts."
    exit 1
  fi
  echo "Waiting for service (${attempt}/${MAX_RETRIES})..."
  attempt=$((attempt + 1))
  sleep "${RETRY_DELAY}"
done

echo "--- GET /health ---"
HEALTH_BODY=$(curl -fsS "${APP_URL}/health")
echo "${HEALTH_BODY}"

if ! echo "${HEALTH_BODY}" | grep -q '"status":"ok"'; then
  echo "ERROR: Unexpected /health payload: ${HEALTH_BODY}"
  exit 1
fi

echo "--- GET / ---"
ROOT_BODY=$(curl -fsS "${APP_URL}/")
echo "${ROOT_BODY}"

echo "=== Smoke Test PASSED ==="
