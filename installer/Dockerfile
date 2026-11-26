FROM alpine:3.20

LABEL org.opencontainers.image.source="https://github.com/HostZen/yolks" \
      org.opencontainers.image.description="Install-script image with curl, jq, xz, tar and git" \
      org.opencontainers.image.licenses="MIT"

RUN apk add --no-cache bash ca-certificates curl jq xz tar git file coreutils findutils

ENTRYPOINT ["/bin/bash"]
