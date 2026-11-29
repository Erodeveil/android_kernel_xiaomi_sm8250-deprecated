#!/usr/bin/env bash
# Pre-flight: make sure the selected device/flavor can actually be built from this source ref.
#   DEFCONFIG  FRAGMENTS  DTS_HINT  DEVICE  FLAVOR
set -euo pipefail
cfg=arch/arm64/configs
if [ ! -f "$cfg/$DEFCONFIG" ]; then
  echo "::error::defconfig '$DEFCONFIG' does not exist in this source ref ($DEVICE/$FLAVOR)."
  echo "Available vendor defconfigs:"; ls "$cfg/vendor" 2>/dev/null | head -40
  exit 1
fi
for f in ${FRAGMENTS:-}; do
  [ -f "$cfg/$f" ] || { echo "::error::config fragment '$f' does not exist in this source ref."; exit 1; }
done
if [ -n "${DTS_HINT:-}" ] && [ -z "$(find arch/arm64/boot/dts -iname "$DTS_HINT" -print -quit)" ]; then
  msg="No device-specific DTS matching '$DTS_HINT' in this source ref: building the generic SoC kernel for $DEVICE/$FLAVOR. Flash Image only and keep the stock dtb."
  echo "::warning::$msg"
  echo "NO_DEVICE_DTS=1" >> "${GITHUB_ENV:-/dev/null}"
  echo "> :warning: $msg" >> "${GITHUB_STEP_SUMMARY:-/dev/null}"
fi
echo "target OK: $DEVICE/$FLAVOR -> $DEFCONFIG ${FRAGMENTS:+(+ $FRAGMENTS)}"
