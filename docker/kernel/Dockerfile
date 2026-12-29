# Toolchain for building the kernel alone (the ROM build uses the one from the Android source)
FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
  clang-19 llvm-19 lld-19 gcc libc6-dev make bc bison flex libssl-dev libelf-dev \
  python3 perl cpio kmod gzip lz4 xz-utils rsync git ca-certificates file device-tree-compiler \
  && rm -rf /var/lib/apt/lists/* \
  && for t in clang ld.lld llvm-ar llvm-nm llvm-strip llvm-objcopy llvm-objdump llvm-readelf llvm-as llvm-link llvm-dis; do ln -sf /usr/lib/llvm-19/bin/$t /usr/local/bin/$t; done \
  && ln -sf /usr/bin/python3 /usr/local/bin/python
