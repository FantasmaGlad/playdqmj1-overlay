#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 3 ]; then
  echo "usage: write-ebuild.sh <tag> <directory of the archives> <directory of the package>" >&2
  exit 2
fi

scripts=$(dirname "$(realpath "$0")")
tag=$1
archives=$2
package=$3
name=playdqmj1-bin-${tag#v}
# shellcheck source=.github/scripts/release-names.sh
source "$scripts/../.github/scripts/release-names.sh"

digest() {
  "$1" < "$2" | cut -d ' ' -f 1
}

describe() {
  local archive="$archives/playdqmj1-linux-$1.tar.gz"
  [ -s "$archive" ] || fail "$archive is absent or empty"
  echo "DIST $name-$2.tar.gz $(stat --format=%s "$archive") BLAKE2B $(digest b2sum "$archive") SHA512 $(digest sha512sum "$archive")"
}

check_names playdqmj1-linux-{aarch64,x86_64}.tar.gz
amd64=$(describe x86_64 amd64)
arm64=$(describe aarch64 arm64)
cp "$scripts/playdqmj1-bin.ebuild" "$package/$name.ebuild"
printf '%s\n' "$amd64" "$arm64" >> "$package/Manifest"
