#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "usage: latest-release.sh <current version>" >&2
  exit 2
fi

current=$1
tag=v$current
# shellcheck source=.github/scripts/release-names.sh
source "$(dirname "$(realpath "$0")")/release-names.sh"

# shellcheck disable=SC2119
check_names
tag=$(gh release view --repo "$REPOSITORY" --json tagName --jq .tagName)
# shellcheck disable=SC2119
check_names
if [ "$tag" = "v$current" ]; then
  echo "$current is the latest version, nothing to update" >&2
  tag=
elif [ "$(printf '%s\n' "v$current" "$tag" | sort --version-sort | tail -n 1)" != "$tag" ]; then
  fail "the latest release is older than $current"
fi
echo "tag=$tag" | tee -a "${GITHUB_OUTPUT:-/dev/null}"
