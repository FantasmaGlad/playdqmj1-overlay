#!/usr/bin/env bash
set -euo pipefail

script=$(dirname "$(realpath "$0")")/advance-main.sh
work=$(mktemp -d)
trap 'rm -rf "${work:?}"' EXIT
export HOME="$work" GIT_CONFIG_NOSYSTEM=1 WORK="$work" PATH="$work/bin:$PATH" GITHUB_REPOSITORY=FantasmaGlad/example
readonly BRANCH=feat/v0.2.0 MESSAGE="feat(cask): update to 0.2.0"
failures=0

report() {
  echo "$1 $2"
  [ "$1" = OK ] || failures=$((failures + 1))
}

check() {
  local name=$1
  shift
  if "$@"; then report OK "$name"; else report ERROR "$name: $output"; fi
}

create_gh() {
  mkdir "$work/bin"
  cat > "$work/bin/gh" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
echo "$*" >> "$WORK/calls"
case "$1" in
  auth) [ "$*" = "auth setup-git" ] ;;
  workflow)
    [ "$2 $4 $5 $6" = "run --repo FantasmaGlad/example --ref" ]
    git -C "$WORK/origin.git" rev-parse --verify --quiet "refs/heads/$7" >> "$WORK/calls"
    ;;
  api)
    if [ "$2 ${3:-}" = "--method POST" ]; then
      [ "$4" = "repos/FantasmaGlad/example/statuses/$(git -C "$WORK/origin.git" rev-parse "refs/heads/feat/v0.2.0")" ]
      [ "$5 $6 $7 $9" = "-f state=success -f -f" ]
      echo "${8#context=}" >> "$WORK/stated"
      exit
    fi
    [ "$2" = "repos/FantasmaGlad/example/commits/$(git -C "$WORK/origin.git" rev-parse "refs/heads/feat/v0.2.0")/check-runs?filter=latest&per_page=100" ]
    [ ! -e "$WORK/before-answer" ] || . "$WORK/before-answer"
    count=$(($(cat "$WORK/count") + 1))
    echo "$count" > "$WORK/count"
    [ -e "$WORK/answer-$count" ] || count=last
    [ -s "$WORK/answer-$count" ] || exit 1
    cat "$WORK/answer-$count"
    ;;
  *) exit 2 ;;
esac
STUB
  chmod +x "$work/bin/gh"
}

runs() {
  local run
  for run in "$@"; do
    IFS=: read -r name conclusion app <<< "$run"
    jq -n --arg name "$name" --arg conclusion "$conclusion" --argjson app "${app:-15368}" \
      '{$name, app: {id: $app}, status: (if $conclusion == "" then "in_progress" else "completed" end), $conclusion}'
  done | jq -s '{check_runs: .}'
}

create_repository() {
  rm -rf "$work/origin.git" "$work/clone" "$work"/answer-* "$work/before-answer"
  : > "$work/calls"
  : > "$work/stated"
  echo 0 > "$work/count"
  git init --quiet --bare --initial-branch=main "$work/origin.git"
  git clone --quiet "$work/origin.git" "$work/clone" 2> /dev/null
  mkdir -p "$work/clone/Casks"
  echo old > "$work/clone/Casks/playdqmj1.rb"
  echo other > "$work/clone/README.md"
  git -C "$work/clone" add --all
  git -C "$work/clone" -c user.name=Test -c user.email=test@example.org commit --quiet --message first
  git -C "$work/clone" push --quiet origin HEAD:main
  before=$(at main)
  runs "ci result:success" "dependency review:success" "workflow-lint:success" "CodeQL (actions):success" > "$work/answer-last"
}

at() {
  git -C "$work/origin.git" rev-parse --verify --quiet "refs/heads/$1"
}

change() {
  (cd "$work/clone" && bash -euc "$1" && git add --all && git diff --cached --binary > "$work/patch" && git reset --quiet --hard)
}

run() {
  output=$(cd "$work/clone" && "$script" "$work/patch" "$BRANCH" "$MESSAGE" 'Casks/playdqmj1\.rb' 0 3 2>&1) && status=0 || status=$?
}

refused() {
  [ "$status" = 1 ] && [[ "$output" == *"$1"* ]] && [ "$(at main)" = "$before" ] && ! at "$BRANCH" && ! grep -q mirror.yml "$work/calls"
}

unstated() {
  [ ! -s "$work/stated" ]
}

check_advance() {
  create_repository
  change 'echo new > Casks/playdqmj1.rb'
  git -C "$work/origin.git" branch "$BRANCH" main
  git -C "$work/clone" config user.name Someone
  run
  check "a checked change reaches main" test "$status $(git -C "$work/origin.git" show main:Casks/playdqmj1.rb)" = "0 new"
  check "it is one commit after the former main" test "$(at main~1)" = "$before"
  check "its author is the robot and its message is the expected one" test \
    "$(git -C "$work/origin.git" log -1 --format='%an %cn %B' main)" = "github-actions[bot] github-actions[bot] $MESSAGE"
  check "the four results are stated on the commit" test "$(paste -s -d , "$work/stated")" = \
    "ci result,dependency review,workflow-lint,CodeQL (actions)"
  check "the branch is gone" test -z "$(at "$BRANCH")"
  check "the checks run on the commit, the copy after main" test "$(grep -v ^api "$work/calls" | paste -s -d ' ')" = \
    "auth setup-git workflow run ci.yml --repo FantasmaGlad/example --ref $BRANCH $(at main) workflow run dependencies.yml --repo FantasmaGlad/example --ref $BRANCH $(at main) workflow run mirror.yml --repo FantasmaGlad/example --ref main $(at main)"
}

check_changes() {
  local name edit
  while IFS='|' read -r name edit; do
    create_repository
    change "$edit"
    run
    check "$name is refused" refused "refused change"
    check "$name is never pushed" test -z "$(grep workflow "$work/calls" || true)"
  done <<'CASES'
another file|echo new > README.md
another file beside the cask|echo new > Casks/playdqmj1.rb; echo new > Casks/other.rb
a file whose name contains the one of the cask|mkdir -p x/Casks; echo new > x/Casks/playdqmj1.rb
a file whose name begins like the cask|echo new > Casks/playdqmj1.rb.old
the cask as a link|ln -sf ../README.md Casks/playdqmj1.rb
the cask as a program|chmod +x Casks/playdqmj1.rb
a workflow|mkdir -p .github/workflows; echo new > .github/workflows/ci.yml
CASES
  create_repository
  : > "$work/patch"
  run
  check "an empty change is refused" refused "does not apply to main"
  change 'echo new > Casks/playdqmj1.rb'
  sed -i 's/^-old/-older/' "$work/patch"
  run
  check "a change of another file content is refused" refused "does not apply to main"
}

check_checks() {
  local good=("dependency review:success" "workflow-lint:success" "CodeQL (actions):success") conclusion
  for conclusion in failure cancelled skipped; do
    create_repository
    change 'echo new > Casks/playdqmj1.rb'
    runs "ci result:$conclusion" "${good[@]}" > "$work/answer-last"
    run
    check "a check that ends with $conclusion stops the change" refused "a check of"
    check "nothing is stated after $conclusion" unstated
  done
  create_repository
  change 'echo new > Casks/playdqmj1.rb'
  runs "ci result:success" "workflow-lint:success" "CodeQL (actions):success" > "$work/answer-last"
  run
  check "an absent check stops the change" refused "are not finished"
  check "nothing is stated for an absent check" unstated
  create_repository
  runs "ci result:success:99" "${good[@]}" > "$work/answer-last"
  run
  check "a check of another application does not count" refused "are not finished"
  create_repository
  runs "ci result:" "${good[@]}" > "$work/answer-1"
  : > "$work/answer-2"
  runs "ci result:success" "${good[@]}" > "$work/answer-last"
  run
  check "a check in progress, then an outage, are waited for" test "$status $(cat "$work/count") $(at main~1)" = "0 3 $before"
}

check_race() {
  create_repository
  change 'echo new > Casks/playdqmj1.rb'
  git -C "$work/clone" switch --quiet --create other
  git -C "$work/clone" -c user.name=Test -c user.email=test@example.org commit --quiet --allow-empty --message second
  before=$(git -C "$work/clone" rev-parse HEAD)
  git -C "$work/clone" switch --quiet --detach main
  printf 'git -C "%s" push --quiet origin other:main\n' "$work/clone" > "$work/before-answer"
  run
  check "a main that moved meanwhile is kept" refused "main does not take"
}

create_gh
check_advance
check_changes
check_checks
check_race
[ "$failures" -eq 0 ]
