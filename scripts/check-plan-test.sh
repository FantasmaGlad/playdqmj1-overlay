#!/usr/bin/env bash
set -euo pipefail

root=$(realpath "$(dirname "$(realpath "$0")")/..")
failures=0
readonly BINARY="[binary  N     ] media-libs/mesa-26.2.4
[binary  N     ] x11-libs/libX11-1.8.12"
readonly OLD="have no binary package"

check() {
  local name=$1 expected=$2 cause=$3 plan=$4 output status
  output=$("$root/containers/check-plan.sh" 2>&1 <<< "$plan") && status=0 || status=$?
  if [ "$status" = "$expected" ] && [[ "$output" == *"$cause"* ]] && { [ "$expected" = 0 ] || [[ "$output" == *"$plan"* ]]; }; then
    echo "OK $name"
  else
    echo "ERROR $name: status $status, $output"
    failures=$((failures + 1))
  fi
}

source_of() {
  printf '%s\n[ebuild  N     ] %s\n' "$BINARY" "$1"
}

check "a plan of binary packages is admitted" 0 "" "$BINARY"
for name in virtual/libudev-251-r2 acct-group/video-0-r3 x11-libs/libX11-1.8.12 x11-libs/libxkbcommon-1.11.0 x11-base/xorg-proto-2024.1 \
  dev-libs/wayland-1.24.0 media-libs/alsa-lib-1.2.14 media-libs/libglvnd-1.7.0 media-libs/vulkan-loader-1.4.321; do
  check "$name is small enough to be built" 0 "" "$(source_of "$name")"
done
check "the three packages that arm64 builds are small enough" 0 "" "$BINARY
[ebuild  N    ] sys-auth/elogind-255.24
[ebuild  N    ] sys-apps/dbus-1.16.6
[ebuild  N    ] sys-auth/polkit-128-r1"
for name in sys-devel/gcc-16.1.0 llvm-runtimes/compiler-rt-22.1.0 llvm-core/llvm-22.1.0 media-libs/mesa-26.2.4 dev-lang/rust-1.101.0 \
  dev-lang/python-3.14.2 x11-libs/gtk+-3.24.51 virtual-heavy/thing-1 media-libs/alsa-library-suite-1 \
  sys-apps/systemd-258.2 sys-auth/polkit-heavy-1; do
  check "$name is refused" 1 "$OLD" "$(source_of "$name")"
done
check "a rebuilt package is refused" 1 "$OLD" "$BINARY
[ebuild     UD ~] sys-devel/gcc-15.2.0 [16.1.0]"
check "a line that cannot be read is refused" 1 "$OLD" "$BINARY
[ebuild"
check "an empty plan is refused" 1 "installs nothing" ""
check "a plan without a package is refused" 1 "installs nothing" "Calculating dependencies... done!"

[ "$failures" = 0 ] || { echo "$failures failures" && exit 1; }
