#!/bin/bash
# Run a command in the LineageOS 24 build environment (offline container).
# usage: tools/android.sh '<shell command>'   e.g. 'm nothing'
# The device, kernel and vendor trees are mounted read-only into android/.
# If keys/ exists, the build is signed with those keys, otherwise with the public test keys.
set -eu
W=$(cd "$(dirname "$0")/.." && pwd)
KEYS=(); [ -d "$W/keys" ] && KEYS=(-v "$W/keys:/src/vendor/lineage-priv/keys:ro")
exec docker run --rm --name "${NAME:-op3-android}" --network none --cap-drop ALL \
  --security-opt no-new-privileges --memory "${MEM:-17g}" --memory-swap "${MEMSWAP:-21g}" -u 1000:1000 -e HOME=/src/.home -e USE_CCACHE=0 \
  -e BUILD_USERNAME=op3 -e BUILD_HOSTNAME=builder \
  -v "$W/android:/src" \
  -v "$W/device:/src/device/oneplus/oneplus3:ro" \
  -v "$W/kernel:/src/kernel/oneplus/msm8996:ro" \
  -v "$W/vendor_oneplus/oneplus3:/src/vendor/oneplus/oneplus3:ro" \
  "${KEYS[@]}" \
  -w /src op3-android-builder bash -c '
    source build/envsetup.sh >/dev/null
    . vendor/lineage/vars/aosp_target_release; lunch "lineage_oneplus3-$aosp_target_release-userdebug" >/tmp/lunch 2>&1 || { cat /tmp/lunch; exit 1; }
    '"$1"
