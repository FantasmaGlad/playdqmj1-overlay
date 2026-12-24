#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -gt 1 ]; then
  echo "usage: admit-ebuilds.sh [new tag]" >&2
  exit 2
fi

readonly KEPT=3
root=$(dirname "$(realpath "$0")")/..
package="$root/games-rpg/playdqmj1-bin"
archives=(playdqmj1-linux-aarch64.tar.gz playdqmj1-linux-x86_64.tar.gz)
work=$(mktemp -d)
trap 'rm -rf "${work:?}"' EXIT

kept_tags() {
  { find "$package" -name '*.ebuild' -printf '%f\n' | sed 's/^playdqmj1-bin-\(.*\)\.ebuild$/v\1/' && printf '%s\n' "$@"; } \
    | sed '/^$/d' | sort --version-sort --unique | tail -n "$KEPT"
}

mkdir "$work/package"
tags=$(kept_tags "$@")
for tag in $tags; do
  "$root/.github/scripts/fetch-release.sh" "$work/$tag" "$tag" "${archives[@]}"
  "$root/.github/scripts/admit-release.sh" "$work/$tag" "$tag" "${archives[@]}"
  "$root/scripts/write-ebuild.sh" "$tag" "$work/$tag" "$work/package"
done
rm -f "${package:?}"/*.ebuild
cp "$work/package"/* "$package/"
