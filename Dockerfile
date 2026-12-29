FROM debian:trixie-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        gnat \
        gprbuild \
        libncursesada-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
