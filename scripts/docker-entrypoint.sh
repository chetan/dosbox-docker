#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -gt 0 ]; then
  exec "$@"
fi

PUID="${PUID:-1000}"
PGID="${PGID:-1000}"
DISPLAY="${DISPLAY:-:1}"
SCREEN_WIDTH="${SCREEN_WIDTH:-1440}"
SCREEN_HEIGHT="${SCREEN_HEIGHT:-900}"
SCREEN_DEPTH="${SCREEN_DEPTH:-24}"
TITLE="${TITLE:-DOSBox}"
export HOME="/config"
export DISPLAY

mount_commands=()
if [ -n "${DOS_DRIVE_MOUNTS:-}" ]; then
  if [[ "$DOS_DRIVE_MOUNTS" == *$'\n'* || "$DOS_DRIVE_MOUNTS" == *$'\r'* ]]; then
    printf 'DOS_DRIVE_MOUNTS must be a single comma-separated list.\n' >&2
    exit 1
  fi
  IFS=, read -r -a drive_mappings <<< "$DOS_DRIVE_MOUNTS"
  declare -A mapped_drives=()
  for mapping in "${drive_mappings[@]}"; do
    drive="${mapping%%=*}"
    drive="${drive^^}"
    mount_path=/dos
    if [[ "$mapping" == *=* ]]; then
      mount_path="${mapping#*=}"
    fi
    if [[ ! "$drive" =~ ^[ABD-X]$ || "$mount_path" != /* || "$mount_path" == *'"'* || ! -d "$mount_path" ]]; then
      printf 'Invalid DOS_DRIVE_MOUNTS entry %q: use A, B, or D–X and an existing absolute container directory.\n' "$mapping" >&2
      exit 1
    fi
    if [[ -n "${mapped_drives[$drive]:-}" ]]; then
      printf 'DOS_DRIVE_MOUNTS lists drive %s more than once.\n' "$drive" >&2
      exit 1
    fi
    mapped_drives[$drive]=1
    mount_commands+=("mount $drive \"$mount_path\"")
  done
fi

if [ "$(id -u)" -eq 0 ]; then
  if [ "$(id -g abc)" != "$PGID" ]; then
    groupmod -o -g "$PGID" abc
  fi
  if [ "$(id -u abc)" != "$PUID" ]; then
    usermod -o -u "$PUID" abc
  fi
fi

mkdir -p \
  /config/.config/openbox \
  /config/Desktop \
  /config/Downloads \
  /config/ssl \
  /dos \
  /run/firefox-web \
  /tmp/.X11-unix \
  /var/lib/nginx/body \
  /var/log/nginx

chmod 1777 /tmp/.X11-unix

if [ ! -f /config/.config/openbox/rc.xml ]; then
  cp /defaults/openbox-rc.xml /config/.config/openbox/rc.xml
fi

CERT_FILE="/config/ssl/cert.pem"
KEY_FILE="/config/ssl/cert.key"
if [ ! -f "$CERT_FILE" ] || [ ! -f "$KEY_FILE" ]; then
  openssl req -x509 -nodes -newkey rsa:2048 -days 3650 \
    -subj "/CN=localhost" \
    -keyout "$KEY_FILE" \
    -out "$CERT_FILE" >/dev/null 2>&1
  chmod 0600 "$KEY_FILE"
  chmod 0644 "$CERT_FILE"
fi

mkdir -p /run/firefox-web/www
ln -sfn /usr/share/novnc/* /run/firefox-web/www/ 2>/dev/null || cp -a /usr/share/novnc/. /run/firefox-web/www/
SAFE_TITLE="$(printf '%s' "$TITLE" | sed 's/[&<>"]/ /g')"
cat > /run/firefox-web/www/index.html <<HTML
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>${SAFE_TITLE}</title>
  <meta http-equiv="refresh" content="0; url=vnc.html?autoconnect=true&amp;resize=remote&amp;path=websockify">
</head>
<body>
  <p>Connecting to ${SAFE_TITLE}...</p>
</body>
</html>
HTML

if [ -n "${PASSWORD_FILE:-}" ] && [ -r "${PASSWORD_FILE}" ]; then
  PASSWORD="$(tr -d '\r\n' < "${PASSWORD_FILE}")"
fi

AUTH_CONF="/run/firefox-web/auth.conf"
if [ -n "${PASSWORD:-}" ]; then
  AUTH_USER="${CUSTOM_USER:-abc}"
  htpasswd -bcB /run/firefox-web/.htpasswd "$AUTH_USER" "$PASSWORD" >/dev/null 2>&1
  chmod 0640 /run/firefox-web/.htpasswd
  cat > "$AUTH_CONF" <<'CONF'
auth_basic "Restricted";
auth_basic_user_file /run/firefox-web/.htpasswd;
CONF
else
  printf '# Authentication disabled (PASSWORD unset)\n' > "$AUTH_CONF"
fi

cp /defaults/nginx.conf /run/firefox-web/nginx.conf

if [ "$(id -u)" -eq 0 ]; then
  chown abc:abc /config /config/.config /config/.config/openbox /config/Desktop /config/Downloads /dos
  chown -R abc:abc /config/ssl /run/firefox-web /var/lib/nginx /var/log/nginx
fi

run_as_abc() {
  if [ "$(id -u)" -eq 0 ]; then
    setpriv --reuid="$PUID" --regid="$PGID" --init-groups env \
      HOME=/config USER=abc DISPLAY="$DISPLAY" \
      XDG_RUNTIME_DIR=/run/firefox-web \
      SDL_VIDEODRIVER=x11 SDL_AUDIODRIVER=dummy \
      "$@"
  else
    env HOME=/config DISPLAY="$DISPLAY" XDG_RUNTIME_DIR=/run/firefox-web SDL_VIDEODRIVER=x11 SDL_AUDIODRIVER=dummy "$@"
  fi
}

dosbox_config=/config/dosbox.conf
runtime_config="$dosbox_config"
if [ "${#mount_commands[@]}" -gt 0 ]; then
  # DOSBox-X can resolve relative settings against the config file's directory.
  runtime_config="$(run_as_abc mktemp /config/.dosbox-runtime.XXXXXX.conf)"
fi

DISP_NUM="${DISPLAY#:}"
rm -f "/tmp/.X${DISP_NUM}-lock" "/tmp/.X11-unix/X${DISP_NUM}"

run_as_abc Xtigervnc "$DISPLAY" \
  -geometry "${SCREEN_WIDTH}x${SCREEN_HEIGHT}" \
  -depth "$SCREEN_DEPTH" \
  -rfbport 5900 \
  "-localhost=${VNC_LOCALHOST:-yes}" \
  -SecurityTypes None \
  -AlwaysShared \
  -AcceptSetDesktopSize=1 &
VNC_PID=$!

for _ in $(seq 1 30); do
  if [ -S "/tmp/.X11-unix/X${DISP_NUM}" ]; then
    break
  fi
  sleep 0.25
done

run_as_abc openbox --config-file /config/.config/openbox/rc.xml &
WM_PID=$!

(
  while true; do
    if [ ! -f "$dosbox_config" ]; then
      printf '[sdl]\nusescancodes=false\n[autoexec]\nmount c /dos\nc:\n' > "$dosbox_config"
      chown abc:abc "$dosbox_config" 2>/dev/null || true
    fi
    if [ "$runtime_config" != "$dosbox_config" ]; then
      # shellcheck disable=SC2016  # $0 is the current awk input line.
      printf '%s\n' "${mount_commands[@]}" | run_as_abc awk '
        FILENAME == "-" { mounts = mounts $0 "\n"; next }
        { sub(/\r$/, ""); print }
        !inserted && tolower($0) ~ /^[[:space:]]*\[autoexec\]/ {
          printf "%s", mounts
          inserted = 1
        }
        END {
          if (!inserted) printf "\n[autoexec]\n%s", mounts
        }
      ' - "$dosbox_config" | run_as_abc tee "$runtime_config" >/dev/null
    fi
    run_as_abc /usr/bin/dosbox -conf "$runtime_config" || true
    sleep 2
  done
) &
APP_LOOP_PID=$!

run_as_abc websockify --web /run/firefox-web/www 127.0.0.1:6080 127.0.0.1:5900 &
WS_PID=$!

nginx -t -c /run/firefox-web/nginx.conf
nginx -c /run/firefox-web/nginx.conf -g "daemon off;" &
NGINX_PID=$!

shutdown_all() {
  kill -TERM "$APP_LOOP_PID" "$NGINX_PID" "$WS_PID" "$WM_PID" "$VNC_PID" 2>/dev/null || true
  wait "$NGINX_PID" "$WS_PID" "$VNC_PID" 2>/dev/null || true
  if [ "$runtime_config" != "$dosbox_config" ]; then
    run_as_abc rm -f "$runtime_config"
  fi
}
trap shutdown_all TERM INT

wait -n "$VNC_PID" "$WS_PID" "$NGINX_PID"
STATUS=$?
shutdown_all
exit "$STATUS"
