#!/usr/bin/env bash
set -euo pipefail

root=$(realpath "$(dirname "$(realpath "$0")")/..")
engine=$(command -v docker || command -v podman)
image=playdqmj1-overlay-try

"$engine" build --quiet --network host --tag "$image" --file "$root/containers/try.Containerfile" "$root/containers"
"$engine" run --rm --name "$image" --network host --volume "$root:/overlay:ro" "$image" /overlay/containers/try.sh
