#!/bin/sh
# Fail unless CI proves that <sha> passed the ci.yml workflow.
#
# Usage: tests/check-ci-green.sh <sha>
#
# <sha> is the commit the release tag points at. A green ci.yml run on that
# exact commit proves it, and so does a green run on main whose commit
# descends from it: the tagged commit is then an ancestor of a tested commit.
# Every query goes through gh, so the token is read from GH_TOKEN and never
# printed. The release checkout carries the full history (fetch-depth: 0), so
# the ancestry test can reach every commit on the branch.
set -eu

if [ "$#" -ne 1 ]; then
  echo "usage: $0 <sha>" >&2
  exit 2
fi

sha=$1
workflow=ci.yml

tmp=$(mktemp -d "${TMPDIR:-/tmp}/aii-check-ci-green.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

# field <json> <name> prints the value of the first "name":"value" pair.
field() {
  printf '%s' "$1" |
    grep -o "\"$2\":\"[^\"]*\"" |
    sed -e 's/^[^:]*:"//' -e 's/"$//'
}

# run_list <args...> stores gh's JSON in $tmp/out; a failed query is fatal.
run_list() {
  if ! gh run list "$@" >"$tmp/out" 2>"$tmp/err"; then
    echo "check-ci-green: gh run list failed" >&2
    cat "$tmp/err" >&2
    exit 1
  fi
}

# Step 1: a run attached to the tagged commit itself.
red=
run_list --workflow "$workflow" --commit "$sha" --limit 1 \
  --json status,conclusion,url
exact=$(cat "$tmp/out")
status=$(field "$exact" status)

if [ "$status" = completed ]; then
  conclusion=$(field "$exact" conclusion)
  if [ "$conclusion" = success ]; then
    url=$(field "$exact" url)
    echo "check-ci-green: CI run for $sha is green ($url)"
    exit 0
  fi
  # A red run does not end the check: a later commit on main may still cover.
  red=${conclusion:-unknown}
elif [ -n "$status" ]; then
  echo "check-ci-green: CI run for $sha is not finished ($status); re-run the release after it completes" >&2
  exit 1
fi

# Step 2: a green run on main whose head descends from the tagged commit.
# The list is capped at 100 runs: a tag older than the last 100 green main
# runs is reported as uncovered instead of being silently accepted.
run_list --workflow "$workflow" --branch main --status success --limit 100 \
  --json headSha
grep -o '"headSha":"[0-9a-f]*"' "$tmp/out" |
  sed -e 's/^[^:]*:"//' -e 's/"$//' >"$tmp/heads"

while IFS= read -r head; do
  [ -n "$head" ] || continue
  git cat-file -e -- "$head^{commit}" >/dev/null 2>&1 || continue
  if git merge-base --is-ancestor -- "$sha" "$head" >/dev/null 2>&1; then
    echo "check-ci-green: CI run on main at $head is green and covers $sha"
    exit 0
  fi
done <"$tmp/heads"

# Step 3: no proof.
if [ -n "$red" ]; then
  echo "check-ci-green: CI run for $sha is not green ($red) and no green run on main covers it" >&2
else
  echo "check-ci-green: no CI run covers $sha; publishing is forbidden" >&2
fi
exit 1
