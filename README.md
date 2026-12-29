# LineageOS 24 (Android 17) for the OnePlus 3T

Build files for an unofficial port of LineageOS 24.0 to the OnePlus 3T. The code is in these repositories:

| Part | Repository | Branch |
|---|---|---|
| Device tree | [lwimmer/android_device_oneplus_oneplus3](https://github.com/lwimmer/android_device_oneplus_oneplus3/tree/op3-24.0) | `op3-24.0` |
| Kernel (4.4) | [lwimmer/android_kernel_oneplus_msm8996](https://github.com/lwimmer/android_kernel_oneplus_msm8996/tree/op3-24.0) | `op3-24.0` |
| Vendor files | [arvedviehweger/proprietary_vendor_oneplus](https://github.com/arvedviehweger/proprietary_vendor_oneplus) | `lineage-22.2` |
| msm8996 HALs, `hardware/oneplus` | pinned in [manifests/op3.xml](manifests/op3.xml) | |

**Download:** test builds are under [Releases](https://github.com/lwimmer/oneplus3-lineage/releases). Read the release notes before installing.

**Experimental, no warranty.** Tested on one phone, a OnePlus 3T (A3003). The OnePlus 3 is untested.

## Status

Works in our tests: touch, Wi-Fi, hotspot, USB tethering, mobile data (LTE), calls and SMS over VoLTE, Bluetooth audio, GPS, NFC, fingerprint, both cameras, video recording, speaker, alert slider, Dash charging, Google apps (MindTheGapps). SELinux is enforcing and the storage is encrypted.

Known limits:
- **VoLTE** is only set up for yesss! (Austria). Other carriers may need an entry in `modemprofile/` and in the CarrierConfig overlay of the device tree.
- **Emergency calls** are untested. Do not use this on your only phone.
- **Play Integrity** fails (basic, device and strong).
- Whether the hardware offload counts hotspot traffic is unclear, so Android may show too little data usage.
- One unexpected restart with an earlier build was never explained.
- The vendor files and firmware are from about 2019 and get no security updates.

## Build

Needs Docker, a few hundred GB of disk space and a lot of memory: the analysis step used more than 40 GB of RAM and swap together. The containers run as user 1000.

```bash
git clone -b op3-24.0 https://github.com/lwimmer/oneplus3-lineage && cd oneplus3-lineage
git clone --depth 1 -b op3-24.0 https://github.com/lwimmer/android_device_oneplus_oneplus3 device
git clone --depth 1 -b op3-24.0 https://github.com/lwimmer/android_kernel_oneplus_msm8996 kernel
git clone --depth 1 -b lineage-22.2 https://github.com/arvedviehweger/proprietary_vendor_oneplus vendor_oneplus
mkdir -p android

docker build -t op3-android-builder docker/android

# LineageOS source and the HALs from manifests/op3.xml
docker run --rm --cap-drop ALL --security-opt no-new-privileges -u 1000:1000 \
  -v "$PWD/android:/src" -v "$PWD/manifests:/manifests:ro" \
  -v "$PWD/tools/sync.sh:/sync.sh:ro" op3-android-builder bash /sync.sh
tools/apply-patches.sh      # again after each sync

# the ROM; MEM and MEMSWAP limit the container (MEMSWAP = RAM plus swap)
MEM=18500m MEMSWAP=56g tools/android.sh 'export SOONG_INCREMENTAL_ANALYSIS=false; m -j6 bacon'
```

The result is in `android/out/target/product/oneplus3/`: the ROM zip and `recovery.img`.

**Signing:** without a `keys/` folder the build uses the public test keys, which is unsafe for daily use. Make your own keys with `lineage/scripts/lineage-priv-template` from the LineageOS source, put them into `keys/` and never publish them. Changing the keys later means erasing the data.

### Kernel only

```bash
docker build -t op3-kernel-builder docker/kernel
docker run --rm --network none --cap-drop ALL --security-opt no-new-privileges -u 1000:1000 \
  -e HOME=/tmp -v "$PWD:/work" op3-kernel-builder bash /work/tools/build-kernel.sh

# put it into an existing, working boot image
docker run --rm --network none --cap-drop ALL -u 1000:1000 -v "$PWD:/work" op3-kernel-builder \
  python3 -I /work/tools/pack.py /work/boot.img /work/out/arch/arm64/boot/Image.gz-dtb /work/boot-new.img
fastboot boot boot-new.img      # starts it once, writes nothing
```

The bootloader loads the device tree at 0x82000000, so the kernel including bss must stay below that. `pack.py` refuses larger ones.

## Install

**This erases the phone.** The bootloader must be unlocked; never relock it with this ROM installed. The `system` partition becomes the container for system, system_ext, product and vendor, and the `splash` partition is used for `/metadata`. Going back to an older ROM was not tried.

1. `fastboot boot recovery.img` with the recovery from the build.
2. Sideload the ROM zip.
3. Start the same recovery again, so that the new partitions are available, and format the data.
4. Optional: sideload MindTheGapps 17.0.0 (arm64) **before the first start**, and again after every ROM update.
5. Restart. The first start takes a few minutes.

We installed with a debug build of the recovery and scripts, so the steps through the recovery's menu are not tested exactly like this.

## Credits

- [arvedviehweger](https://github.com/arvedviehweger): the LineageOS 22.2 port this is based on
- [Inkypen79](https://github.com/Inkypen79): the msm8996 kernel and HALs for LineageOS 24.0
- [LineageOS](https://github.com/LineageOS) and everyone in the commit history

## License

The files in this repository are under the [Apache License 2.0](LICENSE). The device tree, kernel and vendor files have their own licenses.

Made with the help of Claude Code. Not affiliated with LineageOS or OnePlus.
