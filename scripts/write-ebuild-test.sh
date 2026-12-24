#!/usr/bin/env bash
set -euo pipefail

root=$(realpath "$(dirname "$(realpath "$0")")/..")
work=$(mktemp -d)
trap 'rm -rf "${work:?}"' EXIT
package="$work/overlay/games-rpg/playdqmj1-bin"
failures=0

check() {
  local name=$1
  shift
  if "$@"; then
    echo "OK $name"
  else
    echo "ERROR $name: $output"
    failures=$((failures + 1))
  fi
}

run() {
  output=$("$@" 2>&1) && status=0 || status=$?
}

refused() {
  [ "$status" = 1 ] && [[ "$output" == *"$1"* ]]
}

holds() {
  [ "$status" = 0 ] && grep -qxF -- "$2" "$package/$1"
}

contents() {
  find "$package" -type f -printf '%f\n' | LC_ALL=C sort | paste -s -d ' '
}

create_overlay() {
  mkdir -p "$work/overlay/.github" "$package" "$work/archives" "$work/written"
  cp -r "$root/scripts" "$work/overlay/"
  cp -r "$root/.github/scripts" "$work/overlay/.github/"
  cp "$root/games-rpg/playdqmj1-bin/metadata.xml" "$package/"
  cat > "$work/overlay/.github/scripts/fetch-release.sh" <<'STUB'
#!/usr/bin/env bash
[ "$*" = "$1 $2 playdqmj1-linux-aarch64.tar.gz playdqmj1-linux-x86_64.tar.gz" ] || exit 2
mkdir "$1" && echo "$2 arm" > "$1/$3" && echo "$2 intel" > "$1/$4"
STUB
  cat > "$work/overlay/.github/scripts/admit-release.sh" <<'STUB'
#!/usr/bin/env bash
[ "$2" != v0.11.0 ] || { echo "ERROR: $2: not admitted" >&2; exit 1; }
[ "$(cat "$1/$3" "$1/$4" | paste -s -d ' ')" = "$2 arm $2 intel" ] && touch "$1/admitted"
STUB
}

line() {
  local file="$work/archives/$2"
  echo "DIST playdqmj1-bin-$1.tar.gz $(stat --format=%s "$file") BLAKE2B $(b2sum < "$file" | cut -d ' ' -f 1) SHA512 $(sha512sum < "$file" | cut -d ' ' -f 1)"
}

check_written() {
  local package="$work/written" write="$root/scripts/write-ebuild.sh" ebuild=playdqmj1-bin-1.20.3.ebuild tag
  echo arm > "$work/archives/playdqmj1-linux-aarch64.tar.gz"
  echo intel64 > "$work/archives/playdqmj1-linux-x86_64.tar.gz"
  run "$write" v1.20.3 "$work/archives" "$package"
  check "the archive for amd64" holds Manifest "$(line 1.20.3-amd64 playdqmj1-linux-x86_64.tar.gz)"
  check "the archive for arm64" holds Manifest "$(line 1.20.3-arm64 playdqmj1-linux-aarch64.tar.gz)"
  # shellcheck disable=SC2016
  check "the address of the release" holds "$ebuild" 'RELEASE="https://github.com/FantasmaGlad/playdqmj1-client/releases/download/v${PV}"'
  # shellcheck disable=SC2016
  check "the name of the archive for amd64" holds "$ebuild" $'\t''amd64? ( ${RELEASE}/playdqmj1-linux-x86_64.tar.gz -> ${P}-amd64.tar.gz )'
  # shellcheck disable=SC2016
  check "the name of the archive for arm64" holds "$ebuild" $'\t''arm64? ( ${RELEASE}/playdqmj1-linux-aarch64.tar.gz -> ${P}-arm64.tar.gz )'
  check "the architectures" holds "$ebuild" 'KEYWORDS="-* ~amd64 ~arm64"'
  for tag in 1.2.3 v1.2 v1.2.3-rc.1 v01.2.3; do
    run "$write" "$tag" "$work/archives" "$package"
    check "the tag $tag is refused" refused "not a tag vX.Y.Z"
  done
  : > "$work/archives/playdqmj1-linux-x86_64.tar.gz"
  run "$write" v1.2.3 "$work/archives" "$package"
  check "an empty archive is refused" refused "playdqmj1-linux-x86_64.tar.gz is absent or empty"
  check "a refusal writes nothing" test "$(contents)" = "Manifest $ebuild"
}

check_kept() {
  local admit="$work/overlay/scripts/admit-ebuilds.sh" tag before
  for tag in v0.8.0 v0.9.0 v0.10.0; do
    run "$admit" "$tag"
  done
  check "three versions" test "$(contents)" = \
    "Manifest metadata.xml playdqmj1-bin-0.10.0.ebuild playdqmj1-bin-0.8.0.ebuild playdqmj1-bin-0.9.0.ebuild"
  check "the newest one" test "$("$work/overlay/scripts/version.sh")" = 0.10.0
  run "$admit" v0.10.1
  check "a fourth version removes the oldest one" test "$(contents)" = \
    "Manifest metadata.xml playdqmj1-bin-0.10.0.ebuild playdqmj1-bin-0.10.1.ebuild playdqmj1-bin-0.9.0.ebuild"
  check "the archives of the three versions, in order" test "$(cut -d ' ' -f 2 "$package/Manifest" | paste -s -d ' ')" = \
    "$(printf 'playdqmj1-bin-%s-amd64.tar.gz playdqmj1-bin-%s-arm64.tar.gz\n' 0.9.0 0.9.0 0.10.0 0.10.0 0.10.1 0.10.1 | paste -s -d ' ')"
  before=$(cat "$package"/*)
  run "$admit"
  check "the same versions written again" test "$status $(cat "$package"/*)" = "0 $before"
  run "$admit" v0.11.0
  check "a release that is not admitted" refused "v0.11.0: not admitted"
  check "leaves the package as it was" test "$(cat "$package"/*)" = "$before"
}

create_overlay
check_written
check_kept
[ "$failures" -eq 0 ]
