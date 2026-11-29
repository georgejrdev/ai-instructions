#!/usr/bin/env bats

load helpers

@test "java module declares groupId, Maven and Java 21" {
  local file="$AII_ROOT/languages/java/INSTRUCTIONS.md"

  [ -f "$file" ]
  grep -qF 'dev.georgejr' "$file"
  grep -qF 'Maven' "$file"
  grep -qF 'Java 21' "$file"
}

@test "java module contains exactly three rules" {
  local file="$AII_ROOT/languages/java/INSTRUCTIONS.md"

  [ "$(grep -c '^- ' "$file")" -eq 3 ]
}
