FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive \
    DISPLAY=:0 \
    LANG=C.UTF-8

# Step 1: get CA certificates over plain HTTP (apt still verifies package signatures)
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates; \
    rm -rf /var/lib/apt/lists/*

# Step 2: switch Debian repositories to HTTPS (comment lines are ignored by the check)
RUN set -eux; \
    sed -i \
      -e 's|http://deb.debian.org|https://deb.debian.org|g' \
      -e 's|http://security.debian.org|https://security.debian.org|g' \
      /etc/apt/sources.list.d/debian.sources; \
    ! grep -RhE '^[^#]*http://' /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null

# Step 3: install browser, Tor and virtual desktop over HTTPS
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      chromium \
      tor \
      xvfb \
      openbox \
      x11vnc \
      novnc \
      websockify \
      iptables \
      curl \
      procps \
      fonts-liberation \
      fonts-noto-color-emoji \
      dbus-x11; \
    rm -rf /var/lib/apt/lists/*

# Step 4: unprivileged user for Chromium
RUN set -eux; \
    useradd --create-home --shell /bin/bash browser; \
    mkdir -p /var/lib/tor; \
    chown -R debian-tor:debian-tor /var/lib/tor; \
    chmod 700 /var/lib/tor

# Step 5: Tor config
COPY torrc /etc/tor/torrc
RUN chmod 644 /etc/tor/torrc

# Step 6: startup script (strip Windows line endings in case the file was edited on Windows)
COPY start.sh /usr/local/bin/start.sh
RUN set -eux; \
    sed -i 's/\r$//' /usr/local/bin/start.sh; \
    chmod 755 /usr/local/bin/start.sh

EXPOSE 6080

ENTRYPOINT ["/usr/local/bin/start.sh"]
