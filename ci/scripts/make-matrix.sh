#!/usr/bin/env bash
# Build the job matrix (device x flavor) from ci/devices.json.
#   DEVICE  device key or "all"      FLAVOR  aosp | hyperos | both
set -euo pipefail
DEVICE="${DEVICE:?}"; FLAVOR="${FLAVOR:?}"
J="${DEVICES_JSON:-ci/devices.json}"

if [ "$DEVICE" = all ]; then devs=$(jq -c '.devices | keys' "$J"); else
  jq -e --arg d "$DEVICE" '.devices[$d]' "$J" >/dev/null || { echo "::error::unknown device '$DEVICE' in $J"; exit 1; }
  devs=$(jq -nc --arg d "$DEVICE" '[$d]'); fi
if [ "$FLAVOR" = both ]; then flvs='["aosp","hyperos"]'; else flvs=$(jq -nc --arg f "$FLAVOR" '[$f]'); fi

matrix=$(jq -c --argjson devs "$devs" --argjson flvs "$flvs" '
  . as $r
  | { include: [ $devs[] as $d | $flvs[] as $f
      | ($r.defaults * ($r.devices[$d].flavors[$f] // {})) as $c
      | { device: $d, flavor: $f,
          names: ([$d] + ($r.devices[$d].aliases // []) | join(" ")),
          dts_hint: ($r.devices[$d].dts_hint // ""),
          ref: ($c.ref // ""),
          defconfig: $c.defconfig,
          fragments: (($c.fragments // []) | join(" ")),
          extra_config: ($c.extra_config // ""),
          localversion: ($c.localversion // "") } ] }' "$J")

echo "$matrix" | jq .
echo "matrix=$matrix" >> "${GITHUB_OUTPUT:-/dev/stdout}"
