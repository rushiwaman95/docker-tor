
FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

# Convert Debian repositories to HTTPS before accessing APT.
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
      tor \
      iptables \
      curl \
      ca-certificates \
      procps \
    && rm -rf /var/lib/apt/lists/*

COPY torrc /etc/tor/torrc
COPY entrypoint.sh /usr/local/bin/bsdk-tor-entrypoint

RUN chmod 0755 /usr/local/bin/bsdk-tor-entrypoint && \
    mkdir -p /var/lib/tor && \
    chown -R debian-tor:debian-tor /var/lib/tor

EXPOSE 9050 9051 6080

ENTRYPOINT ["/usr/local/bin/bsdk-tor-entrypoint"]
