#!/bin/sh
# Fail unless <tag> equals v$(cat VERSION).
set -eu

if [ "$#" -ne 1 ]; then
  echo "usage: $0 <tag>" >&2
  exit 2
fi

root=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
version=$(cat "$root/VERSION")
expected="v$version"

if [ "$1" = "$expected" ]; then
  exit 0
fi

echo "Tag $1 does not match VERSION ($expected)." >&2
exit 1
