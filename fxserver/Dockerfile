# Not Alpine: FXServer's bundled musl loader also searches /lib and breaks on Alpine's libs.
FROM debian:bookworm-slim

LABEL org.opencontainers.image.source="https://github.com/HostZen/yolks" \
      org.opencontainers.image.description="FXServer (FiveM/RedM) runtime" \
      org.opencontainers.image.licenses="MIT"

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates tzdata iproute2 tini \
 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -d /home/container -s /bin/bash container

COPY --chmod=755 entrypoint.sh /entrypoint.sh
COPY --chmod=755 fxserver /usr/local/bin/fxserver

USER container
ENV USER=container HOME=/home/container
WORKDIR /home/container

# tini as PID 1: the kernel drops signals PID 1 has no handler for, and FXServer (or txAdmin)
# only sets one up partway through boot, so a Stop sent early was ignored until force-killed.
# Under tini, Stop reaches FXServer as a normal process: before its handler exists, it just
# exits. -g signals the whole process group, including the stdin pipe.
STOPSIGNAL SIGINT
ENTRYPOINT ["/usr/bin/tini", "-g", "--", "/entrypoint.sh"]
