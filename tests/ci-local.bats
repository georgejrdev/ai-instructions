#!/usr/bin/env bats
#
# Tests for scripts/ci-local.sh. The script is exercised with fake `act` and
# `docker` binaries on PATH, so the suite needs no Docker, no network and no
# runner image. The fakes record every invocation; the assertions read those
# logs.

setup() {
  TEST_TMP=$(mktemp -d "${TMPDIR:-/tmp}/aii-ci-local.XXXXXX")
  TEST_BIN="$TEST_TMP/bin"
  mkdir -p "$TEST_BIN"
  SCRIPT="$BATS_TEST_DIRNAME/../scripts/ci-local.sh"
  ORIGINAL_PATH=$PATH

  export STUB_DOCKER_CALLS="$TEST_TMP/docker.calls"
  export STUB_ACT_CALLS="$TEST_TMP/act.calls"
  : >"$STUB_DOCKER_CALLS"
  : >"$STUB_ACT_CALLS"

  # The script resolves its own directory, so the fake PATH still needs dirname.
  ln -s "$(command -v dirname)" "$TEST_BIN/dirname"
  write_stubs
}

teardown() {
  PATH=$ORIGINAL_PATH
  rm -rf "$TEST_TMP"
}

write_stubs() {
  cat >"$TEST_BIN/docker" <<'STUB'
#!/bin/sh
set -eu
printf '%s\n' "$*" >>"$STUB_DOCKER_CALLS"
case "${1:-}" in
  info) exit "${STUB_DOCKER_INFO_STATUS:-0}" ;;
  image) exit "${STUB_IMAGE_STATUS:-0}" ;;
  pull) exit "${STUB_PULL_STATUS:-0}" ;;
  ps)
    if [ -n "${STUB_LEFTOVER_CONTAINER:-}" ]; then
      printf '%s\n' "$STUB_LEFTOVER_CONTAINER"
    fi
    exit 0
    ;;
  volume)
    if [ "${2:-}" = "ls" ] && [ -n "${STUB_LEFTOVER_VOLUME:-}" ]; then
      printf '%s\n' "$STUB_LEFTOVER_VOLUME"
    fi
    exit 0
    ;;
  *) exit 0 ;;
esac
STUB

  cat >"$TEST_BIN/act" <<'STUB'
#!/bin/sh
set -eu
printf '%s\n' "$*" >>"$STUB_ACT_CALLS"
exit "${STUB_ACT_STATUS:-0}"
STUB

  chmod +x "$TEST_BIN/docker" "$TEST_BIN/act"
}

run_ci() {
  PATH="$TEST_BIN"
  run /bin/sh "$SCRIPT" "$@"
  PATH=$ORIGINAL_PATH
}

@test "rejects arguments" {
  run_ci lint

  [ "$status" -eq 1 ]
  [[ "$output" == *"takes no arguments"* ]]
}

@test "fails when act is missing" {
  rm -f "$TEST_BIN/act"

  run_ci

  [ "$status" -eq 1 ]
  [[ "$output" == *"act is required"* ]]
}

@test "fails when the Docker daemon is unreachable" {
  export STUB_DOCKER_INFO_STATUS=1

  run_ci

  [ "$status" -eq 1 ]
  [[ "$output" == *"Docker daemon must be running"* ]]
}

@test "pulls the runner image only when it is missing" {
  export STUB_IMAGE_STATUS=1
  run_ci
  [ "$status" -eq 0 ]
  grep -q '^pull catthehacker/ubuntu:act-latest$' "$STUB_DOCKER_CALLS"

  : >"$STUB_DOCKER_CALLS"
  export STUB_IMAGE_STATUS=0
  run_ci
  [ "$status" -eq 0 ]
  ! grep -q '^pull ' "$STUB_DOCKER_CALLS"
}

@test "ACT_IMAGE overrides the runner image" {
  export ACT_IMAGE=example/runner:1
  export STUB_IMAGE_STATUS=1

  run_ci

  [ "$status" -eq 0 ]
  grep -q '^pull example/runner:1$' "$STUB_DOCKER_CALLS"
  grep -q 'ubuntu-latest=example/runner:1' "$STUB_ACT_CALLS"
}

@test "runs act against the ci workflow without a job filter" {
  run_ci

  [ "$status" -eq 0 ]
  args=$(cat "$STUB_ACT_CALLS")
  [[ "$args" == *"push"* ]]
  [[ "$args" == *"-W .github/workflows/ci.yml"* ]]
  [[ "$args" == *"--pull=false"* ]]
  [[ "$args" == *"--container-architecture linux/amd64"* ]]
  [[ "$args" != *" -j "* ]]
}

@test "propagates the act exit code" {
  export STUB_ACT_STATUS=7

  run_ci

  [ "$status" -eq 7 ]
}

@test "removes leftover containers and volumes, even after a failure" {
  export STUB_ACT_STATUS=7
  export STUB_LEFTOVER_CONTAINER=deadbeef
  export STUB_LEFTOVER_VOLUME=act-CI-Lint-deadbeef

  run_ci

  [ "$status" -eq 7 ]
  grep -q '^rm -f deadbeef$' "$STUB_DOCKER_CALLS"
  grep -q '^volume rm act-CI-Lint-deadbeef$' "$STUB_DOCKER_CALLS"
}
