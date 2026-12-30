# renovate: datasource=github-releases depName=ProtonMail/proton-mail-export
ARG PROTON_MAIL_EXPORT_VERSION=1.0.7

FROM golang:1.27.5-trixie AS build

ARG PROTON_MAIL_EXPORT_VERSION

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        clang-format \
        clang-tidy \
        cmake \
        git \
        ninja-build \
        pkg-config \
        tar \
        unzip \
        zip \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src

RUN git clone --depth 1 --recurse-submodules \
        --branch "v${PROTON_MAIL_EXPORT_VERSION}" \
        https://github.com/ProtonMail/proton-mail-export.git .

RUN cmake -S . -B build -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX=/install \
    && cmake --build build --target proton-mail-export-cli --parallel \
    && cmake --install build

FROM debian:trixie-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        gosu \
        libgcc-s1 \
        libstdc++6 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build /install/ /usr/local/
COPY --from=build /src/LICENSE /usr/share/licenses/proton-mail-export/LICENSE
COPY --chmod=755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

ENV HOME=/home/proton-export \
    UID=1000 \
    GID=1000

WORKDIR /data
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
