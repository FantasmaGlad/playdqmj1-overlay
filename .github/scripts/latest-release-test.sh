#!/usr/bin/env bash
set -euo pipefail

script=$(dirname "$(realpath "$0")")/latest-release.sh
work=$(mktemp -d)
trap 'rm -rf "${work:?}"' EXIT
export LATEST="$work/latest" GITHUB_OUTPUT="$work/output" PATH="$work/bin:$PATH"
failures=0

check() {
  local name=$1 latest=$2 current=$3 expected=$4 message=$5 outcome code=0
  : > "$GITHUB_OUTPUT"
  echo "$latest" > "$LATEST"
  outcome=$("$script" "$current" 2>&1) || code=$?
  if [[ "$code $(cat "$GITHUB_OUTPUT")" = "$expected" && "$outcome" == *"$message"* ]]; then
    echo "OK $name"
  else
    echo "ERROR $name: $code $outcome"
    failures=$((failures + 1))
  fi
}

mkdir "$work/bin"
cat > "$work/bin/gh" <<'STUB'
#!/usr/bin/env bash
[ "$*" = "release view --repo FantasmaGlad/playdqmj1-client --json tagName --jq .tagName" ] || exit 2
[ -s "$LATEST" ] && [ "$(cat "$LATEST")" != outage ] || exit 1
cat "$LATEST"
STUB
chmod +x "$work/bin/gh"

check "a newer version" v0.10.0 0.9.0 "0 tag=v0.10.0" ""
check "the same version" v0.1.1 0.1.1 "0 tag=" "nothing to update"
check "an older version" v0.9.0 0.10.0 "1 " "v0.9.0: the latest release is older than 0.10.0"
check "a tag without v" 0.2.0 0.1.1 "1 " "not a tag vX.Y.Z"
check "a prerelease tag" v0.2.0-rc.1 0.1.1 "1 " "not a tag vX.Y.Z"
check "a number of six digits" v100000.0.0 0.1.1 "1 " "not a tag vX.Y.Z"
check "a leading zero" v0.02.0 0.1.1 "1 " "not a tag vX.Y.Z"
check "no current version" v0.2.0 "" "1 " "not a tag vX.Y.Z"
check "a release that cannot be read" outage 0.1.1 "1 " ""
[ "$failures" -eq 0 ]
