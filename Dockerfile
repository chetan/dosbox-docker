# syntax=docker/dockerfile:1.7

ARG DEBIAN_BASE=debian:13.8-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
ARG DOSBOX_VARIANT=classic
ARG DOSBOX_VERSION=0.74.3
ARG DOSBOX_X_VERSION=2026.12.01
ARG DOSBOX_X_SHA256=992444184a171980e7d9b729a6446bacd1ad42003f0314c18587c1fabf6007fe
ARG DOSBOX_STAGING_VERSION=0.83.1
ARG DOSBOX_STAGING_SHA256=3c7c925e28a5c88ae9f9f1a315ad07d91176b135fbe5f6f240eeee148ed176b0
ARG NOVNC_VERSION=1.7.0
ARG NOVNC_SHA256=b1003a11b6e6e8d8f7f5e5586daae7f8ca651d8aee0aa155ff9ac841c48f52c6

FROM ${DEBIAN_BASE} AS dosbox-x-build
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG DOSBOX_X_VERSION
ARG DOSBOX_X_SHA256
ARG DEBIAN_FRONTEND=noninteractive

WORKDIR /tmp/dosbox-x

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      autoconf automake build-essential ca-certificates curl libasound2-dev \
      libavcodec-dev libavformat-dev libavutil-dev libfluidsynth-dev \
      libfreetype-dev libgl-dev libpcap-dev libpng-dev libsdl2-dev \
      libsdl2-net-dev libslirp-dev libswscale-dev libx11-dev libxrandr-dev \
      pkg-config zlib1g-dev; \
    curl -fsSLo /tmp/dosbox-x.tar.gz \
      "https://codeload.github.com/joncampbell123/dosbox-x/tar.gz/refs/tags/dosbox-x-v${DOSBOX_X_VERSION}"; \
    echo "${DOSBOX_X_SHA256}  /tmp/dosbox-x.tar.gz" | sha256sum -c -; \
    tar -xzf /tmp/dosbox-x.tar.gz --strip-components=1; \
    ./autogen.sh; \
    ./configure --enable-sdl2 --prefix=/usr/local; \
    make -j"$(nproc)"; \
    make install DESTDIR=/out; \
    strip /out/usr/local/bin/dosbox-x; \
    install -Dm644 COPYING /out/usr/local/share/doc/dosbox-x/COPYING

FROM ${DEBIAN_BASE} AS desktop-root
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG NOVNC_VERSION
ARG NOVNC_SHA256
ARG DEBIAN_FRONTEND=noninteractive

# The emulator stages reuse the apt lists and remove them before flattening.
# hadolint ignore=DL3009
RUN set -eux; \
    apt-get update; \
    apt-get -y upgrade; \
    apt-get install -y --no-install-recommends \
      apache2-utils ca-certificates curl dbus-x11 fonts-noto-color-emoji \
      fonts-noto-core libegl1 libgl1-mesa-dri mesa-va-drivers \
      nginx-light openbox openssl passwd procps tigervnc-standalone-server \
      tini tzdata util-linux websockify xclip xdg-utils; \
    curl -fsSLo /tmp/novnc.tar.gz \
      "https://github.com/novnc/noVNC/archive/refs/tags/v${NOVNC_VERSION}.tar.gz"; \
    echo "${NOVNC_SHA256}  /tmp/novnc.tar.gz" | sha256sum -c -; \
    mkdir -p /tmp/novnc-src /usr/share/novnc; \
    tar -xzf /tmp/novnc.tar.gz --strip-components=1 -C /tmp/novnc-src; \
    cp -a /tmp/novnc-src/app /tmp/novnc-src/core /tmp/novnc-src/vendor \
      /tmp/novnc-src/vnc.html /tmp/novnc-src/vnc_lite.html /tmp/novnc-src/LICENSE.txt \
      /usr/share/novnc/; \
    rm -rf /tmp/novnc.tar.gz /tmp/novnc-src; \
    groupadd --gid 1000 abc; \
    useradd --uid 1000 --gid 1000 --create-home --home-dir /config \
      --shell /bin/bash --comment 'DOSBox desktop user' abc; \
    mkdir -p /defaults /config /dos /run/firefox-web /var/log/nginx /var/lib/nginx; \
    chown -R abc:abc /config /dos /run/firefox-web /var/log/nginx /var/lib/nginx; \
    rm -rf /tmp/* /var/tmp/*

COPY defaults/ /defaults/
COPY --chmod=0755 scripts/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

FROM desktop-root AS classic-root
RUN apt-get install -y --no-install-recommends dosbox \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

FROM desktop-root AS x-root
COPY --from=dosbox-x-build /out/ /
RUN apt-get install -y --no-install-recommends \
      libasound2t64 libavcodec61 libavformat61 libavutil59 libfluidsynth3 \
      libfreetype6 libpcap0.8t64 libpng16-16t64 libsdl2-2.0-0 libsdl2-net-2.0-0 \
      libslirp0 libswscale8 libx11-6 libxrandr2 zlib1g \
    && ln -s /usr/local/bin/dosbox-x /usr/bin/dosbox \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

FROM desktop-root AS staging-root
ARG TARGETARCH
ARG DOSBOX_STAGING_VERSION
ARG DOSBOX_STAGING_SHA256

RUN set -eux; \
    if [ "$TARGETARCH" != "amd64" ]; then \
      echo "DOSBox Staging publishes a Linux release for amd64 only; build with --platform linux/amd64." >&2; \
      exit 1; \
    fi; \
    apt-get install -y --no-install-recommends xz-utils; \
    release="v${DOSBOX_STAGING_VERSION}"; \
    curl -fsSLo /tmp/dosbox-staging.tar.xz \
      "https://github.com/dosbox-staging/dosbox-staging/releases/download/${release}/dosbox-staging-linux-x86_64-${release}.tar.xz"; \
    echo "${DOSBOX_STAGING_SHA256}  /tmp/dosbox-staging.tar.xz" | sha256sum -c -; \
    mkdir -p /opt/dosbox; \
    tar -xJf /tmp/dosbox-staging.tar.xz --strip-components=1 -C /opt/dosbox; \
    ln -s /opt/dosbox/dosbox /usr/bin/dosbox; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/* /tmp/dosbox-staging.tar.xz

FROM ${DOSBOX_VARIANT}-root AS runtime-root

# ---- Final stage: flattened rootfs (zero base-upgrade waste in Dive) ----
FROM scratch AS runtime-base

ARG BUILD_DATE=unknown
ARG IMAGE_REVISION=""
ARG IMAGE_SOURCE="https://github.com/dgcosenza/dosbox-docker"

# hadolint ignore=DL3067
COPY --from=runtime-root / /

ENV PUID=1000 \
    PGID=1000 \
    TZ=Etc/UTC \
    HOME=/config \
    DISPLAY=:1 \
    TITLE="DOSBox" \
    SCREEN_WIDTH=1440 \
    SCREEN_HEIGHT=900 \
    SCREEN_DEPTH=24 \
    PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games"

EXPOSE 3000 3001 5900
VOLUME ["/config", "/dos"]

HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD ["sh", "-c", "curl -sk -o /dev/null -w '%{http_code}' --max-time 5 https://127.0.0.1:3001/ | grep -qE '^(200|301|302|401)$'"]

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/docker-entrypoint.sh"]

LABEL org.opencontainers.image.title="DOSBox Web Desktop (Debian 13)" \
      org.opencontainers.image.description="Hardened multi-arch Debian 13 (trixie-slim) web-accessible DOSBox desktop using TigerVNC, noVNC, and HTTPS NGINX proxy, maintained by Daniel G. Cosenza from FNX Labs." \
      org.opencontainers.image.url="https://hub.docker.com/r/dgcosenza/dosbox" \
      org.opencontainers.image.source="${IMAGE_SOURCE}" \
      org.opencontainers.image.documentation="${IMAGE_SOURCE}#readme" \
      org.opencontainers.image.revision="${IMAGE_REVISION}" \
      org.opencontainers.image.created="${BUILD_DATE}" \
      org.opencontainers.image.licenses="GPL-2.0-or-later AND MIT" \
      org.opencontainers.image.vendor="Daniel G. Cosenza from FNX Labs" \
      org.opencontainers.image.authors="Daniel G. Cosenza from FNX Labs"

FROM runtime-base AS runtime-classic
ARG DOSBOX_VERSION
LABEL org.opencontainers.image.version="${DOSBOX_VERSION}" \
      io.github.dgcosenza.dosbox.upstream_version="${DOSBOX_VERSION}"

FROM runtime-base AS runtime-x
ARG DOSBOX_X_VERSION
ENV TITLE="DOSBox-X"
LABEL org.opencontainers.image.title="DOSBox-X Web Desktop (Debian 13)" \
      org.opencontainers.image.description="DOSBox-X desktop on Debian 13 with TigerVNC, noVNC, and HTTPS NGINX proxy." \
      org.opencontainers.image.version="${DOSBOX_X_VERSION}" \
      io.github.dgcosenza.dosbox.upstream_version="${DOSBOX_X_VERSION}"

FROM runtime-base AS runtime-staging
ARG DOSBOX_STAGING_VERSION
ENV TITLE="DOSBox Staging"
LABEL org.opencontainers.image.title="DOSBox Staging Web Desktop (Debian 13)" \
      org.opencontainers.image.description="DOSBox Staging desktop on Debian 13 with TigerVNC, noVNC, and HTTPS NGINX proxy." \
      org.opencontainers.image.version="${DOSBOX_STAGING_VERSION}" \
      io.github.dgcosenza.dosbox.upstream_version="${DOSBOX_STAGING_VERSION}"

FROM runtime-${DOSBOX_VARIANT} AS runtime
