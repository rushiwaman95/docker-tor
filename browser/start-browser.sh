
#!/bin/sh

set -eu

: "${DISPLAY:=:0}"
: "${BSDK_VNC_PASSWORD:?Set BSDK_VNC_PASSWORD in .env}"

echo "[bsdk] Starting virtual display..."

Xvfb "$DISPLAY" \
  -screen 0 1440x900x24 \
  -ac \
  +extension GLX \
  +render \
  -noreset \
  >/tmp/xvfb.log 2>&1 &

sleep 2

echo "[bsdk] Starting window manager..."

openbox >/tmp/openbox.log 2>&1 &

echo "[bsdk] Starting VNC server..."

x11vnc \
  -display "$DISPLAY" \
  -localhost \
  -forever \
  -shared \
  -rfbport 5900 \
  -passwd "$BSDK_VNC_PASSWORD" \
  >/tmp/x11vnc.log 2>&1 &

echo "[bsdk] Starting noVNC..."

websockify \
  --web=/usr/share/novnc \
  6080 \
  127.0.0.1:5900 \
  >/tmp/websockify.log 2>&1 &

sleep 2

echo "[bsdk] Starting Chromium through Tor..."

exec chromium \
  --disable-dev-shm-usage \
  --user-data-dir=/tmp/bsdk-profile \
  --proxy-server="socks5://127.0.0.1:9050" \
  --host-resolver-rules="MAP * ~NOTFOUND, EXCLUDE localhost" \
  --proxy-bypass-list="<-loopback>" \
  --disable-quic \
  --no-first-run \
  --no-default-browser-check \
  --start-maximized \
  about:blank
