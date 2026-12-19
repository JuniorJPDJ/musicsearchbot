FROM        python:3.15.3-alpine@sha256:13776e2caf0d34b5e76aedb7cec8682d4912b694e2cfda15ec7391124c1d211b

# renovate: datasource=repology depName=alpine_3_25/gcc versioning=loose
ARG         GCC_VERSION="15.2.0-r9"
# renovate: datasource=repology depName=alpine_3_25/build-base versioning=loose
ARG         BUILD_BASE_VERSION="0.5-r4"
# renovate: datasource=repology depName=alpine_3_25/libffi-dev versioning=loose
ARG         LIBFFI_VERSION="3.8.3-r0"
# renovate: datasource=repology depName=alpine_3_25/libretls-dev versioning=loose
ARG         LIBRETLS_VERSION="3.8.1-r0"
# renovate: datasource=repology depName=alpine_3_25/cargo versioning=loose
ARG         CARGO_VERSION="1.100.1-r0"
# renovate: datasource=repology depName=alpine_3_25/cmake versioning=loose
ARG         CMAKE_VERSION="4.3.4-r0"

ARG         TARGETPLATFORM

WORKDIR     /app

ADD         requirements.txt .

RUN         --mount=type=cache,sharing=locked,target=/root/.cache,id=home-cache-$TARGETPLATFORM \
            --mount=type=cache,sharing=locked,target=/root/.cargo,id=home-cargo-$TARGETPLATFORM \
            apk add --no-cache \
              libgcc=${GCC_VERSION} \
            && \
            apk add --no-cache --virtual .build-deps \
              gcc=${GCC_VERSION} \
              build-base=${BUILD_BASE_VERSION} \
              libffi-dev=${LIBFFI_VERSION} \
              libretls-dev=${LIBRETLS_VERSION} \
              cargo=${CARGO_VERSION} \
              cmake=${CMAKE_VERSION} \
            && \
            pip install -r requirements.txt && \
            apk del .build-deps && \
            chown -R nobody:nogroup /app

COPY        --chown=nobody:nogroup . .
COPY        --chown=nobody:nogroup config.example.yml config.yml

USER        nobody

ENTRYPOINT  [ "python", "deezer.py" ]
