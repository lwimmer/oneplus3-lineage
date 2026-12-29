#!/bin/bash
# Shallow sync of the LineageOS 24.0 source into /src (network needed). Runs in op3-android-builder, see README.md.
set -eu
cd /src
export HOME=/src/.home; mkdir -p "$HOME"
git config --global user.name builder; git config --global user.email builder@localhost
git config --global color.ui false
if [ ! -d .repo/repo ]; then
  [ -d "$HOME/git-repo" ] || git clone -q https://gerrit.googlesource.com/git-repo "$HOME/git-repo"
  python3 "$HOME/git-repo/repo" init -u https://github.com/LineageOS/android -b lineage-24.0 --depth=1 --no-clone-bundle --git-lfs -g default,-darwin </dev/null
fi
mkdir -p .repo/local_manifests; cp /manifests/op3.xml .repo/local_manifests/
python3 "$HOME/git-repo/repo" sync -c --no-tags --no-clone-bundle --optimized-fetch --force-sync -j6 --retry-fetches=3 "$@"
