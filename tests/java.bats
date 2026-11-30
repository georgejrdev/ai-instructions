#!/usr/bin/env bats

load helpers

@test "java module declares groupId, Maven and Java 21" {
  local file="$AII_ROOT/languages/java/INSTRUCTIONS.md"

  [ -f "$file" ]
  grep -qF 'dev.georgejr' "$file"
  grep -qF 'Maven' "$file"
  grep -qF 'Java 21' "$file"
}

@test "java module declares the ComplexType contract" {
  local file="$AII_ROOT/languages/java/INSTRUCTIONS.md"

  grep -qF 'ComplexType<T>' "$file"
  grep -qF 'withValue' "$file"
  grep -qF 'void validate()' "$file"
  grep -qF 'boolean isValid()' "$file"
  grep -qF 'class Email' "$file"
}
