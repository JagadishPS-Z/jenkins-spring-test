#!/bin/sh
set -eu

ENV_NAME="${1:?Usage: $0 <dev|qa|prod> <port>}"
PORT="${2:?Usage: $0 <dev|qa|prod> <port>}"

JAR_FILE="$(ls target/*.jar | grep -v 'original-' | head -n 1)"
if [ ! -f "$JAR_FILE" ]; then
    echo "ERROR: Packaged JAR not found in target/"
    exit 1
fi

LOG_FILE="target/app-${ENV_NAME}.log"
APP_PID=""

cleanup() {
    if [ -n "$APP_PID" ] && kill -0 "$APP_PID" 2>/dev/null; then
        echo "[${ENV_NAME}] Stopping Spring Boot instance (PID ${APP_PID})..."
        kill "$APP_PID" 2>/dev/null || true
        wait "$APP_PID" 2>/dev/null || true
    fi
}
trap cleanup EXIT INT TERM

echo "=========================================="
echo " Deploying spring-jenkins-demo to ${ENV_NAME}"
echo " JAR: ${JAR_FILE}"
echo " Active Profile: ${ENV_NAME} | Port: ${PORT}"
echo "=========================================="

java -jar "$JAR_FILE" --spring.profiles.active="$ENV_NAME" >"$LOG_FILE" 2>&1 &
APP_PID=$!

echo "[${ENV_NAME}] Waiting for /actuator/health on port ${PORT}..."
READY=0
i=1
while [ "$i" -le 30 ]; do
    if curl -fsS "http://localhost:${PORT}/actuator/health" >/dev/null 2>&1; then
        READY=1
        break
    fi
    if ! kill -0 "$APP_PID" 2>/dev/null; then
        echo "ERROR: Application exited unexpectedly. Logs:"
        cat "$LOG_FILE"
        exit 1
    fi
    sleep 1
    i=$((i + 1))
done

if [ "$READY" -ne 1 ]; then
    echo "ERROR: Timed out waiting for application health on port ${PORT}. Logs:"
    cat "$LOG_FILE"
    exit 1
fi

echo "[${ENV_NAME}] Health check response:"
curl -fsS "http://localhost:${PORT}/actuator/health"
echo ""

echo "[${ENV_NAME}] /api/info response:"
INFO_RESPONSE="$(curl -fsS "http://localhost:${PORT}/api/info")"
echo "$INFO_RESPONSE"

EXPECTED_ENV="$(printf '%s' "$ENV_NAME" | tr '[:lower:]' '[:upper:]')"
echo "$INFO_RESPONSE" | grep -q "\"environment\":\"${EXPECTED_ENV}\"" || {
    echo "ERROR: Expected environment ${EXPECTED_ENV} in /api/info response!"
    exit 1
}

echo "[${ENV_NAME}] Smoke verification PASSED!"
