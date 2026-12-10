
FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:0

# HTTPS-only Debian repositories.
RUN set -eux; \
    if [ -f /etc/apt/sources.list.d/debian.sources ]; then \
      sed -i \
        -e 's|http://deb.debian.org|https://deb.debian.org|g' \
        -e 's|http://security.debian.org|https://security.debian.org|g' \
        /etc/apt/sources.list.d/debian.sources; \
    fi; \
    if [ -f /etc/apt/sources.list ]; then \
      sed -i \
        -e 's|http://deb.debian.org|https://deb.debian.org|g' \
        -e 's|http://security.debian.org|https://security.debian.org|g' \
        /etc/apt/sources.list; \
    fi; \
    if grep -R -n 'http://' /etc/apt/sources.list /etc/apt/sources.list.d 2>/dev/null; then \
      echo "ERROR: Non-HTTPS APT repository detected"; \
      exit 1; \
    fi

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      chromium \
      xvfb \
      openbox \
      x11vnc \
      novnc \
      websockify \
      dbus-x11 \
      fonts-liberation \
      fonts-noto-color-emoji \
      ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --uid 1000 --shell /bin/bash browser

COPY start-browser.sh /usr/local/bin/start-browser

RUN chmod 0755 /usr/local/bin/start-browser && \
    mkdir -p /home/browser/.config /tmp/bsdk-profile && \
    chown -R browser:browser /home/browser /tmp/bsdk-profile

USER browser

WORKDIR /home/browser

EXPOSE 6080

ENTRYPOINT ["/usr/local/bin/start-browser"]
