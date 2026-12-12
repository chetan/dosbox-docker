#!/usr/bin/env bash
set -euo pipefail

IMAGE="${1:-dgcosenza/dosbox:ci-candidate}"
NAME="dosbox-ci-smoke-$$"
VOL="dosbox-ci-vol-$$"

cleanup() {
  docker rm -fv "$NAME" >/dev/null 2>&1 || true
  docker volume rm -f "$VOL" >/dev/null 2>&1 || true
}
trap cleanup EXIT

DB_STATUS=0
DB_VER="$(docker run --rm "$IMAGE" /usr/bin/dosbox --version 2>&1)" || DB_STATUS=$?
echo "DOSBox: ${DB_VER}"
printf "%s" "$DB_VER" | grep -qE '^(DOSBox(-X)? version|dosbox-staging, version) '
# DOSBox-X 2026.12.01 exits with status 1 after printing its version.
if [ "$DB_STATUS" -ne 0 ]; then
  test "$DB_STATUS" -eq 1
  printf "%s" "$DB_VER" | grep -q "DOSBox-X version"
fi

docker volume create "$VOL" >/dev/null

SMOKE_USER="testuser"
SMOKE_PASS="smoke-$(date +%s)-$$"
docker run -d --name "$NAME" \
  --security-opt no-new-privileges:true \
  --shm-size 512m \
  -p 127.0.0.1:13001:3001 \
  -e PUID=1000 \
  -e PGID=1000 \
  -e TZ=Etc/UTC \
  -e CUSTOM_USER="$SMOKE_USER" \
  -e PASSWORD="$SMOKE_PASS" \
  -v "${VOL}:/config" \
  "$IMAGE"

HEALTHY=0
for _ in $(seq 1 90); do
  STATUS="$(docker inspect --format '{{.State.Health.Status}}' "$NAME" 2>/dev/null || echo "missing")"
  if [ "$STATUS" = "healthy" ]; then
    HEALTHY=1
    break
  fi
  sleep 1
done
if [ "$HEALTHY" -ne 1 ]; then
  echo "ERROR: Container did not become healthy within 90s" >&2
  docker logs "$NAME" >&2 || true
  exit 1
fi

CODE="$(docker exec "$NAME" curl -sk -o /dev/null -w '%{http_code}' --max-time 5 https://127.0.0.1:3001/)"
test "$CODE" = "401"

AUTH_CODE="$(curl -sk -u "${SMOKE_USER}:${SMOKE_PASS}" -o /dev/null -w '%{http_code}' --max-time 5 https://127.0.0.1:13001/)"
test "$AUTH_CODE" = "200"

PID1_COMM="$(docker exec "$NAME" cat /proc/1/comm)"
test "$PID1_COMM" = "tini"
docker exec "$NAME" ps -eo user,comm | grep -qE '^abc[[:space:]]+Xtigervnc$'
docker exec "$NAME" ps -eo user,comm | grep -qE '^abc[[:space:]]+openbox$'
docker exec "$NAME" ps -eo user,comm | grep -qE '^abc[[:space:]]+nginx$'

VNC_ADDRESS="$(docker exec "$NAME" ss -Hltn4 'sport = :5900' | awk '{print $4}')"
test "$VNC_ADDRESS" = "127.0.0.1:5900"

if docker exec "$NAME" sh -c "curl -sk -o /dev/null -w '%{http_code}' --max-time 3 https://127.0.0.1:59999/ | grep -qE '^(200|301|302|401)$'"; then
  echo "ERROR: healthcheck unexpectedly passed on closed port 59999" >&2
  exit 1
fi

SAVED_CONFIG="$(docker exec "$NAME" cat /config/dosbox.conf)"
docker rm -fv "$NAME" >/dev/null
docker run -d --name "$NAME" \
  --security-opt no-new-privileges:true \
  -v "${VOL}:/config" -v /games \
  -e VNC_LOCALHOST=no -e DOS_DRIVE_MOUNTS=D,E=/games \
  "$IMAGE"

for _ in $(seq 1 15); do
  if docker exec "$NAME" sh -c 'grep -qs "^mount E " /config/.dosbox-runtime.*.conf'; then
    break
  fi
  sleep 1
done

docker exec "$NAME" python3 -c '
import socket
with socket.create_connection((socket.gethostname(), 5900), timeout=5) as conn:
    with conn.makefile("rb") as stream:
        assert stream.readline().startswith(b"RFB ")
'

EFFECTIVE_AUTOEXEC="$(docker exec "$NAME" sh -c 'sed -n "/^\[autoexec\]/,\$p" /config/.dosbox-runtime.*.conf')"
EXPECTED_AUTOEXEC="$(printf '[autoexec]\nmount D "/dos"\nmount E "/games"\nmount c /dos\nc:\n')"
test "$EFFECTIVE_AUTOEXEC" = "$EXPECTED_AUTOEXEC"
test "$(docker exec "$NAME" cat /config/dosbox.conf)" = "$SAVED_CONFIG"

echo "==> DOSBox smoke test PASSED."
