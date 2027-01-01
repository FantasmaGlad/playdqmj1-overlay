#!/usr/bin/env bash
set -euo pipefail

readonly SMALL=(
  'acct-group/[a-z0-9_-]+'
  'acct-user/[a-z0-9_-]+'
  'virtual/[A-Za-z0-9+_-]+'
  'sys-apps/dbus'
  'sys-auth/(elogind|polkit)'
  'x11-base/(xcb-proto|xorg-proto)'
  'x11-libs/(libX[A-Za-z0-9]+|libxcb|libxkbcommon|libxshmfence|libdrm|libpciaccess|xtrans)'
  'x11-misc/(compose-tables|xkeyboard-config)'
  'dev-libs/(wayland|wayland-protocols)'
  'dev-util/(vulkan-headers|wayland-scanner)'
  'media-libs/(alsa-lib|alsa-topology-conf|alsa-ucm-conf|libglvnd|vulkan-loader)'
)
plan=$(cat)

refuse() {
  printf '%s:\n%s\n' "$1" "$plan"
  exit 1
}

grep -qE '^\[(binary|ebuild)' <<< "$plan" || refuse "the plan of the dependencies installs nothing"
admitted=$(IFS='|' && echo "${SMALL[*]}")
if grep '^\[ebuild' <<< "$plan" | grep -vE "^\[ebuild[^]]*\] ($admitted)-[0-9][^ ]*( |\$)" > /dev/null; then
  refuse "dependencies have no binary package, the images of try.Containerfile are too old"
fi
