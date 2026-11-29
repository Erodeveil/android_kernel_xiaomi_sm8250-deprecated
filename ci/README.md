# Kernel CI (BakaSU + SUSFS)

Run: Actions -> "Build kernel (BakaSU + SUSFS)" -> Run workflow. Defaults are the recommended settings.

## Choosing what to build
- `device`: one codename, or `all` (every device in `ci/devices.json`).
- `flavor`: `aosp`, `hyperos`, or `both`. One job per device x flavor.

## ci/devices.json  (this is where HyperOS vs AOSP actually differ)
Each flavor can set:
- `ref`        kernel source branch/tag for that flavor (empty = branch the workflow was run on)
- `defconfig`  e.g. `vendor/alioth_defconfig`
- `fragments`  list of config fragments under `arch/arm64/configs/`, merged on top
- `extra_config`, `localversion`

The workflow refuses to build if the defconfig/fragments don't exist in the chosen ref, and warns
if no device DTS (`dts_hint`) exists (then only a generic SoC kernel is built: flash Image only, keep stock dtb).

Note: if a flavor uses a different `ref`, the SUSFS patch (`ci/patches/`) must still apply to that branch.
