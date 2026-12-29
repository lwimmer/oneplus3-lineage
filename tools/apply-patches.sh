#!/bin/bash
# Apply patches/<project>/*.patch to android/ (skips those already applied).
cd "$(dirname "$0")/../patches" && P=$PWD; r=0
for f in $(find . -name '*.patch' | sort); do
  d=../android/$(dirname "$f")
  if git -C "$d" apply --reverse --check "$P/$f" 2>/dev/null; then echo "already applied: $f"
  elif git -C "$d" apply "$P/$f"; then echo "applied: $f"
  else echo "FAILED: $f"; r=1; fi
done; exit $r
