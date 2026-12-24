#!/usr/bin/env bash
set -euo pipefail

find "$(dirname "$(realpath "$0")")/../games-rpg/playdqmj1-bin" -name 'playdqmj1-bin-*.ebuild' -printf '%f\n' \
  | sed 's/^playdqmj1-bin-\(.*\)\.ebuild$/\1/' | sort --version-sort | tail -n 1
