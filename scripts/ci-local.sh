#!/bin/sh
# Replay the GitHub Actions CI workflow locally with act.
#
# This is the reference implementation of the local replay rule in
# core/ci-cd.md. It checks the prerequisites, pulls the runner image once,
# runs every job of .github/workflows/ci.yml and removes the containers and
# volumes that act leaves behind. The workflow file is the source of truth:
# nothing is copied or rewritten here.
set -eu

ROOT=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

ACT_IMAGE=${ACT_IMAGE:-catthehacker/ubuntu:act-latest}
WORKFLOW=.github/workflows/ci.yml
CONTAINER_PREFIX=act-CI-

fail() {
  printf 'ci-local: %s\n' "$1" >&2
  exit 1
}

# act removes its container on success but can leave stopped containers and
# volumes after a failure. Keep the toolcache volume (it holds the downloaded
# actions) and drop the per-run resources.
# shellcheck disable=SC2329 # invoked indirectly by the trap below
cleanup() {
  containers=$(docker ps -aq --filter "name=$CONTAINER_PREFIX" 2>/dev/null || true)
  if [ -n "$containers" ]; then
    # shellcheck disable=SC2086 # word splitting is intended: this is an id list
    docker rm -f $containers >/dev/null 2>&1 || true
  fi
  volumes=$(docker volume ls -q --filter "name=$CONTAINER_PREFIX" 2>/dev/null || true)
  if [ -n "$volumes" ]; then
    # shellcheck disable=SC2086 # word splitting is intended: this is a name list
    docker volume rm $volumes >/dev/null 2>&1 || true
  fi
  return 0
}

if [ "$#" -ne 0 ]; then
  fail "this script takes no arguments; run 'make ci-local' (ACT_IMAGE overrides the image)."
fi

command -v act >/dev/null 2>&1 || fail "act is required: https://nektosact.com/installation"
docker info >/dev/null 2>&1 || fail "the Docker daemon must be running and reachable."
[ -f "$WORKFLOW" ] || fail "$WORKFLOW not found; run this script from a clone of the pack."

trap cleanup EXIT INT TERM

if ! docker image inspect "$ACT_IMAGE" >/dev/null 2>&1; then
  printf 'Pulling %s (first run only)...\n' "$ACT_IMAGE" >&2
  docker pull "$ACT_IMAGE" || fail "cannot pull the runner image $ACT_IMAGE."
fi

printf 'Replaying %s with act (%s)...\n' "$WORKFLOW" "$ACT_IMAGE" >&2
status=0
act push \
  -W "$WORKFLOW" \
  -P "ubuntu-latest=$ACT_IMAGE" \
  --pull=false \
  --container-architecture linux/amd64 || status=$?

exit "$status"
