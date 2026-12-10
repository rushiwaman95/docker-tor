
FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:0

# Force Debian repositories to HTTPS
RUN set -eux; \
    sed -i \
      -e 's|http://deb.debian.org|https://deb.debian.org|g' \
      -e 's|http://security.debian.org|https://security.debian.org|g' \
      /etc/apt/sources.list.d/debian.sources; \
    ! grep -R 'http://' /etc/apt/sources.list* /etc/apt/sources.list.d/* 2>/dev/null

# Install browser, Tor and virtual desktop
RUN apt-get update && \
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
      ca-certificates \
      procps \
      fonts-liberation \
      fonts-noto-color-emoji \
      dbus-x11 \
    && rm -rf /var/lib/apt/lists/*

# Create unprivileged browser user
RUN useradd --create-home --uid 1000 --shell /bin/bash browser && \
    mkdir -p /home/browser/.config /tmp/bsdk-profile /var/lib/tor && \
    chown -R browser:browser /home/browser /tmp/bsdk-profile && \
    chown -R debian-tor:debian-tor /var/lib/tor

COPY torrc /etc/tor/torrc
COPY start.sh /usr/local/bin/bsdk-start

RUN chmod 0755 /usr/local/bin/bsdk-start

EXPOSE 6080

ENTRYPOINT ["/usr/local/bin/bsdk-start"]
