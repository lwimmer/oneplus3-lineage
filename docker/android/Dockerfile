FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
  git git-lfs curl ca-certificates python3 python3-protobuf perl rsync zip unzip xz-utils lz4 zstd \
  bc bison flex build-essential libssl-dev libelf-dev libncurses-dev zlib1g-dev \
  libxml2-utils xsltproc imagemagick fontconfig gnupg openssl ccache procps file \
  && rm -rf /var/lib/apt/lists/* \
  && ln -sf /usr/bin/python3 /usr/local/bin/python \
  && useradd -u 1000 -m builder
