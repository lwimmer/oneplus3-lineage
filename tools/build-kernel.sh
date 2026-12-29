#!/bin/bash
# usage: build.sh [make args]; runs in op3-kernel-builder, source ro, output in /work/out
set -o pipefail
mkdir -p /work/out; cd /work/kernel
M="make O=/work/out ARCH=arm64 LLVM=1 LLVM_IAS=1 CC=clang LD=ld.lld AR=llvm-ar NM=llvm-nm OBJCOPY=llvm-objcopy OBJDUMP=llvm-objdump STRIP=llvm-strip CLANG_TRIPLE=aarch64-linux-gnu- HOSTCC=gcc KBUILD_BUILD_USER=op3 KBUILD_BUILD_HOST=builder"
$M vendor/xiaomi/mi8996_defconfig >/work/out/config.log 2>&1 || { tail -30 /work/out/config.log; exit 1; }
cat arch/arm64/configs/vendor/oneplus/oneplus3.config - > /work/out/frag <<C
# CONFIG_LTO_CLANG is not set
CONFIG_LTO_NONE=y
C
( cd /work/out && KCONFIG_CONFIG=.config bash /work/kernel/scripts/kconfig/merge_config.sh -m -O /work/out .config frag ) >>/work/out/config.log 2>&1
$M olddefconfig >>/work/out/config.log 2>&1 || { tail -30 /work/out/config.log; exit 1; }
time $M -j7 "$@" Image.gz-dtb >/work/out/build.log 2>&1; r=$?
echo "exit $r"; grep -nE 'error:|undefined (symbol|reference)|\*\*\*|No rule' /work/out/build.log | sort -u -t: -k2 | head -80; tail -5 /work/out/build.log; ls -l /work/out/arch/arm64/boot 2>/dev/null
exit $r
