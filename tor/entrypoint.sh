
#!/bin/sh

set -eu

echo "[bsdk] Configuring network firewall..."

# Clear existing OUTPUT rules.
iptables -F OUTPUT

# Default-deny outbound traffic.
iptables -P OUTPUT DROP

# Allow local loopback for Chromium-to-Tor and VNC communication.
iptables -A OUTPUT -o lo -j ACCEPT

# Allow replies to incoming connections, including noVNC.
iptables -A OUTPUT \
  -m conntrack \
  --ctstate ESTABLISHED,RELATED \
  -j ACCEPT

# Allow outbound traffic only from the dedicated Tor user.
iptables -A OUTPUT \
  -m owner \
  --uid-owner debian-tor \
  -j ACCEPT

echo "[bsdk] Firewall configured."
echo "[bsdk] Starting Tor..."

exec su -s /bin/sh debian-tor -c \
  'exec tor -f /etc/tor/torrc'
