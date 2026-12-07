ARG JAVA_VERSION=25

# The malware scanners need Java 17+; images older than that carry a small Java 21 for them.
FROM eclipse-temurin:21-jre AS scanner-java
ARG JAVA_VERSION
RUN mkdir /out && if [ "$JAVA_VERSION" -lt 17 ]; then cp -a /opt/java/openjdk /out/java; fi

FROM eclipse-temurin:${JAVA_VERSION}-jre
ARG JAVA_VERSION

LABEL org.opencontainers.image.source="https://github.com/HostZen/yolks" \
      org.opencontainers.image.description="Java ${JAVA_VERSION} runtime for Minecraft: Java Edition servers and proxies" \
      org.opencontainers.image.licenses="MIT"

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates tzdata iproute2 tini fontconfig \
 && rm -rf /var/lib/apt/lists/* \
 && (userdel -r ubuntu 2>/dev/null || true) \
 && useradd -m -d /home/container -s /bin/bash container \
 && mkdir -p -m 755 /opt/hostzen/scan

# MCAntiMalware (GPL-3.0, https://github.com/OpticFusion1/MCAntiMalware) for plugins and
# Nekodetector (MIT, https://github.com/MCRcortex/nekodetector) for fractureiser in mods.
ADD --chmod=644 --checksum=sha256:32a65d758d14328931f5c83a700858ee50499935731eb9be91906c67819710f9 \
    https://github.com/OpticFusion1/MCAntiMalware/releases/download/15.16/MCAntiMalware.jar /opt/hostzen/scan/MCAntiMalware.jar
ADD --chmod=644 --checksum=sha256:ef63a068302ff795b19b22ba4d105d35f753bf621230c3bf5077e9ee1cc834ba \
    https://github.com/MCRcortex/nekodetector/releases/download/Version-1.1-pre/jarscanner-1.1-SNAPSHOT.jar /opt/hostzen/scan/nekodetector.jar
COPY --from=scanner-java /out/ /opt/hostzen/scan/

COPY --chmod=755 entrypoint.sh /entrypoint.sh
COPY --chmod=755 minecraft /usr/local/bin/minecraft
COPY --chmod=755 malware-scan /usr/local/bin/malware-scan

USER container
ENV USER=container HOME=/home/container JAVA_MAJOR=${JAVA_VERSION}
WORKDIR /home/container

# tini as PID 1 so Stop (SIGTERM) reaches Java at any point of boot; Java's shutdown hooks
# then save the worlds. -g signals the whole process group.
STOPSIGNAL SIGTERM
ENTRYPOINT ["/usr/bin/tini", "-g", "--", "/entrypoint.sh"]
