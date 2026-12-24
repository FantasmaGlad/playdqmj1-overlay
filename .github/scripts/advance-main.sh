#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 4 ]; then
  echo "usage: advance-main.sh <patch> <branch> <commit message> <expression of the paths> [pause] [attempts]" >&2
  exit 2
fi

readonly ACTIONS_APP=15368
readonly CHECKS=("ci result" "dependency review" "workflow-lint" "CodeQL (actions)")
patch=$1
branch=$2
message=$3
paths=$4
pause=${5:-30}
attempts=${6:-180}

fail() {
  echo "ERROR: $1" >&2
  exit 1
}

commit_patch() {
  local change
  git apply --cached "$patch" || fail "the change does not apply to main"
  while IFS= read -r change; do
    [[ "$change" =~ ^:[0-9]{6}\ (100644|000000)\ [0-9a-f]+\ [0-9a-f]+\ [AMD]$'\t'($paths)$ ]] || fail "refused change: $change"
  done < <(git diff --cached --raw --no-renames)
  git -c user.name="github-actions[bot]" -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
    commit --quiet --message "$message"
}

remove_branch() {
  if git ls-remote --exit-code origin "refs/heads/$branch" > /dev/null; then
    git push --quiet origin --delete "refs/heads/$branch"
  fi
}

state_of_checks() {
  gh api "repos/$GITHUB_REPOSITORY/commits/$1/check-runs?filter=latest&per_page=100" | jq -r --argjson app "$ACTIONS_APP" '
    [.check_runs[] | select(.app.id == $app)] as $runs
    | [$ARGS.positional[] as $name | [$runs[] | select(.name == $name)]
      | if length == 0 or any(.[]; .status != "completed") then "pending"
        elif all(.[]; .conclusion == "success") then "success" else "failure" end]
    | if any(.[]; . == "failure") then "failure" elif all(.[]; . == "success") then "success" else "pending" end
  ' --args "${CHECKS[@]}"
}

wait_for_checks() {
  local attempt state
  for ((attempt = 1; attempt <= attempts; attempt++)); do
    state=$(state_of_checks "$1") || state="not readable"
    echo "checks of $1: $state"
    case "$state" in
      success) return ;;
      failure) fail "a check of $1 failed, main stays as it is" ;;
    esac
    sleep "$pause"
  done
  fail "the checks of $1 are not finished, main stays as it is"
}

state_results() {
  local name
  for name in "${CHECKS[@]}"; do
    gh api --method POST "repos/$GITHUB_REPOSITORY/statuses/$1" -f state=success -f context="$name" \
      -f description="Read as successful in the run of this commit" > /dev/null
  done
}

gh auth setup-git
commit_patch
commit=$(git rev-parse HEAD)
remove_branch
trap remove_branch EXIT
git push --quiet origin "HEAD:refs/heads/$branch"
for workflow in ci.yml dependencies.yml; do
  gh workflow run "$workflow" --repo "$GITHUB_REPOSITORY" --ref "$branch"
done
wait_for_checks "$commit"
state_results "$commit"
git push --quiet origin HEAD:refs/heads/main || fail "main does not take $commit"
gh workflow run mirror.yml --repo "$GITHUB_REPOSITORY" --ref main
echo "main is at $commit: $message"
