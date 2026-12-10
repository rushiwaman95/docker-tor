#!/bin/bash

set -Eeuo pipefail

: "${VNC_PASSWORD:?Set VNC_PASSWORD environment variable}"

echo "[bsdk] Starting firewall..."

iptables -F OUTPUT
iptables -P OUTPUT DROP

iptables -A OUTPUT -o lo -j ACCEPT

iptables -A OUTPUT \
  -m conntrack \
  --ctstate ESTABLISHED,RELATED \
  -j ACCEPT

iptables -A OUTPUT \
  -m owner \
  --uid-owner debian-tor \
  -j ACCEPT

echo "[bsdk] Starting Tor..."

su -s /bin/bash debian-tor -c \
  "tor -f /etc/tor/torrc" \
  >/tmp/tor.log 2>&1 &

TOR_PID=$!

cleanup() {
  echo "[bsdk] Shutting down..."
  kill "$TOR_PID" 2>/dev/null || true
  kill "$XVFB_PID" 2>/dev/null || true
  kill "$OPENBOX_PID" 2>/dev/null || true
  kill "$X11VNC_PID" 2>/dev/null || true
  kill "$NOVNC_PID" 2>/dev/null || true
  kill "$CHROMIUM_PID" 2>/dev/null || true
}

trap cleanup EXIT INT TERM

echo "[bsdk] Waiting for Tor bootstrap..."

TOR_READY=0

for i in $(seq 1 120); do
  if curl --silent --fail \
    --socks5-hostname 127.0.0.1:9050 \
    https://check.torproject.org/api/ip >/dev/null; then
    TOR_READY=1
    break
  fi

  if ! kill -0 "$TOR_PID" 2>/dev/null; then
    echo "[bsdk] Tor process stopped."
    cat /tmp/tor.log || true
    exit 1
  fi

  sleep 2
done

if [ "$TOR_READY" != "1" ]; then
  echo "[bsdk] Tor did not become ready."
  cat /tmp/tor.log || true
  exit 1
fi

echo "[bsdk] Tor connected."

echo "[bsdk] Starting virtual display..."

Xvfb :0 -screen 0 1440x900x24 -ac \
  >/tmp/xvfb.log 2>&1 &

XVFB_PID=$!

sleep 2

openbox >/tmp/openbox.log 2>&1 &
OPENBOX_PID=$!

x11vnc \
  -display :0 \
  -localhost \
  -forever \
  -shared \
  -rfbport 5900 \
  -passwd "$VNC_PASSWORD" \
  >/tmp/vnc.log 2>&1 &

X11VNC_PID=$!

websockify \
  --web=/usr/share/novnc \
  6080 127.0.0.1:5900 \
  >/tmp/novnc.log 2>&1 &

NOVNC_PID=$!

echo "[bsdk] Starting Chromium..."

su -s /bin/bash browser -c '
  chromium \
    --user-data-dir=/tmp/bsdk-profile \
    --proxy-server=socks5://127.0.0.1:9050 \
    --host-resolver-rules="MAP * ~NOTFOUND, EXCLUDE localhost" \
    --disable-quic \
    --no-first-run \
    --no-default-browser-check \
    --start-maximized \
    --no-sandbox \
    about:blank
' &

CHROMIUM_PID=$!

echo "[bsdk] Ready. Open http://localhost:6080/vnc.html"

wait "$CHROMIUM_PID"
