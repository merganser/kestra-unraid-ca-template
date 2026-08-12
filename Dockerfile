ARG KESTRA_VERSION=v1.3.20
FROM kestra/kestra:${KESTRA_VERSION}

USER root

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl gosu \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --system kestra-unraid \
    && useradd --system --gid kestra-unraid --home-dir /config --shell /bin/bash --no-create-home kestra-unraid \
    && mkdir -p /config/kestra /config/storage /config/tmp

COPY root/ /

RUN chmod 0755 /usr/local/bin/kestra-unraid-entrypoint /usr/local/bin/kestra-healthcheck

ENV PUID=99 \
    PGID=100 \
    UMASK=022 \
    KESTRA_CONFIG_FILE=/config/kestra/application.yml \
    KESTRA_STORAGE_PATH=/config/storage \
    KESTRA_TMP_PATH=/config/tmp

VOLUME ["/config"]
EXPOSE 8080 8081

HEALTHCHECK --interval=30s --timeout=10s --start-period=90s --retries=5 CMD ["kestra-healthcheck"]

ENTRYPOINT ["/usr/local/bin/kestra-unraid-entrypoint"]
CMD ["server", "standalone", "--worker-thread=128"]
