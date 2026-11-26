# Not Alpine: FXServer's bundled musl loader also searches /lib and breaks on Alpine's libs.
FROM debian:bookworm-slim

LABEL org.opencontainers.image.source="https://github.com/HostZen/yolks" \
      org.opencontainers.image.description="FXServer (FiveM/RedM) runtime" \
      org.opencontainers.image.licenses="MIT"

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates tzdata iproute2 \
 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -d /home/container -s /bin/bash container

COPY --chmod=755 entrypoint.sh /entrypoint.sh
COPY --chmod=755 fxserver /usr/local/bin/fxserver

USER container
ENV USER=container HOME=/home/container
WORKDIR /home/container

STOPSIGNAL SIGINT
ENTRYPOINT ["/entrypoint.sh"]
