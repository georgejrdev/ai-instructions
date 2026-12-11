#!/usr/bin/env bats

load helpers

setup() {
  setup_tmp
}

teardown() {
  teardown_tmp
}

@test "check-version accepts a tag that matches VERSION" {
  run sh "$AII_ROOT/tests/check-version.sh" "v$(cat "$AII_ROOT/VERSION")"

  [ "$status" -eq 0 ]
}

@test "check-version rejects a tag that does not match VERSION" {
  run sh "$AII_ROOT/tests/check-version.sh" v0.0.0

  [ "$status" -eq 1 ]
  [[ "$output" == *"does not match VERSION"* ]]
}

@test "release-notes groups conventional commits since the previous tag" {
  local repo="$TEST_TMP/release-repo"
  mkdir -p "$repo"
  (
    cd "$repo" || exit 1
    git init -q -b main
    git config user.email t@t
    git config user.name t
    printf 'a\n' > file.txt
    git add file.txt
    git commit -qm "feat: initial feature"
    git tag v1.0.0
    printf 'b\n' >> file.txt
    git add file.txt
    git commit -qm "fix: correct behavior"
    printf 'c\n' >> file.txt
    git add file.txt
    git commit -qm "docs: update guide"
    git tag v1.1.0
  )

  run bash -c 'cd "$1" && sh "$2" "$3"' _ "$repo" "$AII_ROOT/tests/release-notes.sh" v1.1.0

  [ "$status" -eq 0 ]
  [[ "$output" == *"fix: correct behavior"* ]]
  [[ "$output" == *"docs: update guide"* ]]
  [[ "$output" != *"feat: initial feature"* ]]
}

# make_ci_repo builds a linear three-commit repository on main and a stub gh.
# C1 < C2 < C3 are the commits; STUB_DIR holds the canned JSON that answers
# each gh call, and the stub is first on PATH, so no test reaches the network.
make_ci_repo() {
  CI_REPO="$TEST_TMP/ci-repo"
  STUB_DIR="$TEST_TMP/ci-stub"
  mkdir -p "$CI_REPO" "$STUB_DIR" "$TEST_TMP/bin"
  (
    cd "$CI_REPO" || exit 1
    git init -q -b main
    git config user.email t@t
    git config user.name t
    printf 'a\n' >file.txt
    git add file.txt
    git commit -qm "feat: first"
    printf 'b\n' >>file.txt
    git add file.txt
    git commit -qm "feat: second"
    printf 'c\n' >>file.txt
    git add file.txt
    git commit -qm "feat: third"
  )
  C1=$(cd "$CI_REPO" && git rev-parse HEAD~2)
  C2=$(cd "$CI_REPO" && git rev-parse HEAD~1)
  C3=$(cd "$CI_REPO" && git rev-parse HEAD)
  cat >"$TEST_TMP/bin/gh" <<'STUB'
#!/bin/sh
printf '%s\n' "$*" >>"$GH_STUB_DIR/argv"
case " $* " in
  *" --commit "*) cat "$GH_STUB_DIR/exact.json" ;;
  *" --branch main "*) cat "$GH_STUB_DIR/main.json" ;;
  *) echo "stub gh: unexpected arguments: $*" >&2; exit 1 ;;
esac
STUB
  chmod +x "$TEST_TMP/bin/gh"
  export PATH="$TEST_TMP/bin:$PATH"
  export GH_STUB_DIR="$STUB_DIR"
  export GH_TOKEN=dummy
}

# stub_runs <exact|main> <json> installs the JSON the stub gh returns.
stub_runs() {
  printf '%s\n' "$2" >"$STUB_DIR/$1.json"
}

# check_ci_green <sha> runs the release gate inside the fixture repository.
check_ci_green() {
  run bash -c 'cd "$1" && sh "$2" "$3"' _ "$CI_REPO" "$AII_ROOT/tests/check-ci-green.sh" "$1"
}

@test "check-ci-green accepts a green run for the tagged commit" {
  make_ci_repo
  stub_runs exact '[{"status":"completed","conclusion":"success","url":"https://example.test/runs/1"}]'
  stub_runs main "[]"

  check_ci_green "$C3"

  [ "$status" -eq 0 ]
  [[ "$output" == *"$C3"* ]]
  [[ "$output" == *"is green"* ]]
  grep -Fq -- "--commit $C3" "$STUB_DIR/argv"
}

@test "check-ci-green accepts a green main head that descends from the tagged commit" {
  make_ci_repo
  stub_runs exact "[]"
  stub_runs main "[{\"headSha\":\"$C3\"}]"

  check_ci_green "$C1"

  [ "$status" -eq 0 ]
  [[ "$output" == *"$C3"* ]]
  [[ "$output" == *"covers $C1"* ]]
}

@test "check-ci-green rejects a tag that the green main head does not cover" {
  make_ci_repo
  stub_runs exact "[]"
  stub_runs main "[{\"headSha\":\"$C2\"}]"

  check_ci_green "$C3"

  [ "$status" -eq 1 ]
  [[ "$output" == *"no CI run covers $C3"* ]]
}

@test "check-ci-green rejects a commit with no CI run" {
  make_ci_repo
  stub_runs exact "[]"
  stub_runs main "[]"

  check_ci_green "$C1"

  [ "$status" -eq 1 ]
  [[ "$output" == *"no CI run covers $C1"* ]]
}

@test "check-ci-green reports a run that is still in progress" {
  make_ci_repo
  stub_runs exact '[{"status":"in_progress","conclusion":null,"url":"https://example.test/runs/2"}]'
  stub_runs main "[]"

  check_ci_green "$C2"

  [ "$status" -eq 1 ]
  [[ "$output" == *"$C2"* ]]
  [[ "$output" == *"not finished (in_progress)"* ]]
}

@test "check-ci-green rejects a red run with no covering green run" {
  make_ci_repo
  stub_runs exact '[{"status":"completed","conclusion":"failure","url":"https://example.test/runs/3"}]'
  stub_runs main "[]"

  check_ci_green "$C2"

  [ "$status" -eq 1 ]
  [[ "$output" == *"is not green (failure)"* ]]
  [[ "$output" == *"no green run on main covers it"* ]]
}

@test "check-ci-green fails when gh run list fails" {
  make_ci_repo
  cat >"$TEST_TMP/bin/gh" <<'STUB'
#!/bin/sh
echo "gh: HTTP 403" >&2
exit 1
STUB
  chmod +x "$TEST_TMP/bin/gh"

  check_ci_green "$C1"

  [ "$status" -eq 1 ]
  [[ "$output" == *"gh run list failed"* ]]
  [[ "$output" == *"HTTP 403"* ]]
}

@test "check-ci-green requires exactly one argument" {
  run sh "$AII_ROOT/tests/check-ci-green.sh"

  [ "$status" -eq 2 ]
  [[ "$output" == *"usage:"* ]]
}
