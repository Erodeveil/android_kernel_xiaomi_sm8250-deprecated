#!/usr/bin/env bash
# Integrate BakaSU (latest) + SUSFS v2.3.0 (inline hook mode) into this
# sm8250 / 4.19 non-GKI kernel tree.  Idempotent: safe to run twice.
#
#   BAKASU_REF   BakaSU branch / tag / commit   (default: main = latest)
#
# Order matters: BakaSU must be set up BEFORE the inline-hook script runs,
# because the script inspects drivers/kernelsu to decide which hooks exist.
set -euo pipefail

KERNEL_ROOT="$(pwd)"
CI_DIR="${CI_DIR:-$KERNEL_ROOT/ci}"
BAKASU_REF="${BAKASU_REF:-main}"

[ -f "$KERNEL_ROOT/Makefile" ] || { echo "run from kernel root"; exit 1; }

echo "::group::BakaSU ($BAKASU_REF)"
rm -rf KernelSU drivers/kernelsu
git checkout -- drivers/Makefile drivers/Kconfig 2>/dev/null || true
curl -fsSL "https://raw.githubusercontent.com/Baka-SU/BakaSU/main/kernel/setup.sh" \
  | bash -s -- "$BAKASU_REF"
( cd KernelSU && echo "BakaSU @ $(git rev-parse --short HEAD) ($(git log -1 --format=%cd --date=short))" )
echo "::endgroup::"

echo "::group::SUSFS v2.3.0 kernel side (4.19)"
if [ -f fs/susfs.c ]; then
  echo "SUSFS already present, skipping"
else
  git apply --check "$CI_DIR/patches/0001-susfs-v2.3.0-4.19-sm8250.patch"
  git apply --whitespace=nowarn "$CI_DIR/patches/0001-susfs-v2.3.0-4.19-sm8250.patch"
fi
echo "::endgroup::"

echo "::group::SUSFS inline hooks for BakaSU"
bash "$CI_DIR/scripts/susfs_inline_hook_patches.sh"
echo "::endgroup::"

# Sanity: every hook the BakaSU build will check for must exist
missing=0
for sym in ksu_handle_execveat_sucompat ksu_handle_faccessat ksu_handle_stat \
           ksu_handle_sys_read ksu_handle_input_handle_event ksu_handle_sys_reboot; do
  grep -rq "$sym" fs drivers/input kernel/reboot.c || { echo "MISSING hook: $sym"; missing=1; }
done
[ "$missing" = 0 ] || exit 1
echo "Integration OK"
