#!/usr/bin/env bats
#
# Tests for scripts/deps-check.sh. The suite is self-contained: it runs the
# checker against the real repository once, then against temporary fixtures
# under $TEST_TMP. It needs no Docker and no network.

load helpers

setup() {
  setup_tmp
  CHECKER="$AII_ROOT/scripts/deps-check.sh"
  REPO="$TEST_TMP/repo"
  mkdir -p "$REPO/docs" "$REPO/bin" "$REPO/scripts" "$REPO/.github/workflows"
}

teardown() {
  teardown_tmp
}

# write_header writes the eight-column inventory header, without any data row.
write_header() {
  cat >"$REPO/docs/dependencies.md" <<'EOF'
# Dependency inventory

| Name | Class | Scope | Declared in | Purpose | License | Network | Approved |
| --- | --- | --- | --- | --- | --- | --- | --- |
EOF
}

# add_row appends one data row to the fixture inventory.
add_row() {
  printf '| %s |\n' "$1" >>"$REPO/docs/dependencies.md"
}

run_checker() {
  run sh "$CHECKER" "$REPO"
}

@test "the checker passes on the real repository" {
  run sh "$CHECKER"

  [ "$status" -eq 0 ]
}

@test "a complete fixture inventory passes" {
  write_header
  add_row "sh | 3. System command | runtime | README.md:Runtime utilities | Shell. | n/a (OS-provided) | none | pre-existing"
  printf 'Runtime utilities, provided by the operating system.\n' >"$REPO/README.md"
  printf 'bats 1.0.0\n' >"$REPO/tools.txt"

  run_checker

  [ "$status" -eq 0 ]
}

@test "fails when the inventory is missing a column" {
  cat >"$REPO/docs/dependencies.md" <<'EOF'
| Name | Class | Scope | Declared in | Purpose | License | Approved |
| --- | --- | --- | --- | --- | --- | --- |
EOF

  run_checker

  [ "$status" -ne 0 ]
  [[ "$output" == *"expected 8 columns"* ]]
}

@test "fails when an executable is used but not declared" {
  write_header
  cat >"$REPO/scripts/extra.sh" <<'EOF'
#!/bin/sh
uname -a
EOF

  run_checker

  [ "$status" -ne 0 ]
  [[ "$output" == *"uname is used but not declared"* ]]
}

@test "fails for a command that is not installed on this machine" {
  write_header
  cat >"$REPO/scripts/extra.sh" <<'EOF'
#!/bin/sh
definitely-not-installed-cmd -x
EOF

  run_checker

  [ "$status" -ne 0 ]
  [[ "$output" == *"definitely-not-installed-cmd is used but not declared"* ]]
}

@test "fails on a quoted third-party action ref" {
  write_header
  cat >"$REPO/.github/workflows/ci.yml" <<'EOF'
jobs:
  build:
    steps:
      - uses: actions/checkout@v4
      - uses: "evil/action@v3"
EOF

  run_checker

  [ "$status" -ne 0 ]
  [[ "$output" == *"evil/action"* ]]
  [[ "$output" != *"actions/checkout"* ]]
}

@test "fails on a third-party action tracked by a branch" {
  write_header
  cat >"$REPO/.github/workflows/ci.yml" <<'EOF'
jobs:
  build:
    steps:
      - uses: evil/action@main
EOF

  run_checker

  [ "$status" -ne 0 ]
  [[ "$output" == *"evil/action"* ]]
}

@test "accepts a third-party action pinned to a full commit SHA" {
  write_header
  cat >"$REPO/.github/workflows/ci.yml" <<'EOF'
jobs:
  build:
    steps:
      - uses: evil/action@0123456789abcdef0123456789abcdef01234567
EOF

  run_checker

  [ "$status" -eq 0 ]
}

@test "fails when a tools.txt tool is not installed" {
  write_header
  printf 'definitely-not-installed 1.0.0\n' >"$REPO/tools.txt"

  run_checker

  [ "$status" -ne 0 ]
  [[ "$output" == *"definitely-not-installed is not installed"* ]]
}

@test "fails when an installed tool is below its minimum version" {
  write_header
  printf 'bats 99.0.0\n' >"$REPO/tools.txt"

  run_checker

  [ "$status" -ne 0 ]
  [[ "$output" == *"does not satisfy the minimum"* ]]
}

@test "fails on a third-party action pinned only by major version" {
  write_header
  cat >"$REPO/.github/workflows/ci.yml" <<'EOF'
jobs:
  build:
    steps:
      - uses: actions/checkout@v4
      - uses: evil/action@v3
EOF

  run_checker

  [ "$status" -ne 0 ]
  [[ "$output" == *"evil/action"* ]]
  [[ "$output" != *"actions/checkout"* ]]
}

@test "allows a first-party action pinned by major version" {
  write_header
  cat >"$REPO/.github/workflows/ci.yml" <<'EOF'
jobs:
  build:
    steps:
      - uses: actions/checkout@v4
EOF

  run_checker

  [ "$status" -eq 0 ]
}

@test "fails on a floating image tag without allow-floating" {
  write_header
  cat >"$REPO/.github/workflows/ci.yml" <<'EOF'
jobs:
  build:
    steps:
      - run: docker run example/tool:latest
EOF

  run_checker

  [ "$status" -ne 0 ]
  [[ "$output" == *"example/tool:latest"* ]]
  [[ "$output" == *"allow-floating"* ]]
}

@test "accepts a floating image tag marked allow-floating" {
  write_header
  add_row "example/tool:latest | 5. Container image and runner | dev | README.md:Runtime utilities | allow-floating image. | n/a (not redistributed) | install | pre-existing"
  printf 'Runtime utilities, provided by the operating system.\n' >"$REPO/README.md"
  cat >"$REPO/.github/workflows/ci.yml" <<'EOF'
jobs:
  build:
    steps:
      - run: docker run example/tool:latest
EOF

  run_checker

  [ "$status" -eq 0 ]
}

@test "fails when Declared in points to a missing file" {
  write_header
  add_row "ghost | 3. System command | runtime | docs/missing.md:key | Ghost. | n/a (OS-provided) | none | pre-existing"

  run_checker

  [ "$status" -ne 0 ]
  [[ "$output" == *"Declared in file not found"* ]]
}

@test "fails when Declared in points to a missing key" {
  write_header
  add_row "sh | 3. System command | runtime | README.md:absent-key | Shell. | n/a (OS-provided) | none | pre-existing"
  printf 'Runtime utilities, provided by the operating system.\n' >"$REPO/README.md"

  run_checker

  [ "$status" -ne 0 ]
  [[ "$output" == *"Declared in key not found"* ]]
}

@test "fails when a floating image is listed without allow-floating" {
  write_header
  add_row "example/tool:latest | 5. Container image and runner | dev | README.md:Runtime utilities | Unmarked image. | n/a (not redistributed) | install | pre-existing"
  printf 'Runtime utilities, provided by the operating system.\n' >"$REPO/README.md"
  cat >"$REPO/.github/workflows/ci.yml" <<'EOF'
jobs:
  build:
    steps:
      - run: docker run example/tool:latest
EOF

  run_checker

  [ "$status" -ne 0 ]
  [[ "$output" == *"not marked allow-floating"* ]]
}

@test "fails when a data row has fewer than eight columns" {
  write_header
  add_row "sh | 3. System command | runtime | README.md:Runtime utilities | Shell. | n/a (OS-provided) | none"

  run_checker

  [ "$status" -ne 0 ]
  [[ "$output" == *"expected 8 columns"* ]]
}

@test "parses tools.txt against a stubbed tool" {
  write_header
  mkdir -p "$TEST_TMP/stub"
  cat >"$TEST_TMP/stub/fake-tool" <<'EOF'
#!/bin/sh
printf 'fake-tool 2.5.0\n'
EOF
  chmod +x "$TEST_TMP/stub/fake-tool"
  printf 'fake-tool 2.0.0\n' >"$REPO/tools.txt"

  run env PATH="$TEST_TMP/stub:$PATH" sh "$CHECKER" "$REPO"

  [ "$status" -eq 0 ]

  printf 'fake-tool 9.0.0\n' >"$REPO/tools.txt"

  run env PATH="$TEST_TMP/stub:$PATH" sh "$CHECKER" "$REPO"

  [ "$status" -ne 0 ]
  [[ "$output" == *"does not satisfy the minimum"* ]]
}

@test "compares multi-segment versions numerically" {
  write_header
  mkdir -p "$TEST_TMP/stub"
  cat >"$TEST_TMP/stub/multi-tool" <<'EOF'
#!/bin/sh
printf 'multi-tool 1.10.0\n'
EOF
  chmod +x "$TEST_TMP/stub/multi-tool"
  printf 'multi-tool 1.9.0\n' >"$REPO/tools.txt"

  run env PATH="$TEST_TMP/stub:$PATH" sh "$CHECKER" "$REPO"

  [ "$status" -eq 0 ]

  printf 'multi-tool 1.10.1\n' >"$REPO/tools.txt"

  run env PATH="$TEST_TMP/stub:$PATH" sh "$CHECKER" "$REPO"

  [ "$status" -ne 0 ]
  [[ "$output" == *"does not satisfy the minimum"* ]]
}
