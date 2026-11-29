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
