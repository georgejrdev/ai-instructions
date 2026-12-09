#!/bin/sh
# deps-check - offline dependency checker for this pack.
#
# It runs five assertions over the repository and fails with file:line:
#   1. docs/dependencies.md exists and has the eight columns.
#   2. Every executable cited in bin/, scripts/ and the Makefile is declared.
#   3. Every tool in tools.txt is installed and satisfies its minimum version.
#   4. No third-party action is pinned only by a ref (a full commit SHA is
#      required) and no floating container tag is used without an
#      allow-floating inventory row.
#   5. Every Declared in value resolves to an existing file and key.
#
# Assertion 2 uses a simple, documented parser: it looks for command positions
# at the start of a line, after |, &&, ||, ; and $(, and inside Makefile
# recipes. It ignores shell builtins and keywords, heredoc bodies, function
# definitions and calls to them, and case pattern lists. Quoted strings are
# masked before the split, so awk and sed programs and message text are never
# read as commands; a command substitution inside a double-quoted string is
# still scanned. A token is checked whether or not it is installed, so an
# undeclared tool is reported before it ever reaches the machine.
#
# The checker is offline and never calls Docker.
set -eu

ROOT=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
if [ "$#" -gt 0 ]; then
  ROOT=$1
fi
cd "$ROOT"

fail=0
inv=docs/dependencies.md

TMP_CHECK=$(mktemp -d "${TMPDIR:-/tmp}/deps-check.XXXXXX") || {
  printf 'deps-check: cannot create a temporary directory\n' >&2
  exit 1
}
trap 'rm -rf "$TMP_CHECK"' EXIT HUP INT TERM

is_shell_builtin() {
  case "$1" in
    : | . | break | continue | eval | exec | exit | export | readonly | return | set | shift | times | trap | unset | alias | bg | cd | command | false | fc | fg | getopts | hash | jobs | kill | pwd | read | true | type | ulimit | umask | unalias | wait | printf | echo | test | local | let | if | then | else | elif | fi | for | in | do | done | while | until | "case" | "esac" | select | time | function | "[" | "[[" | "]]" | "{" | "}") return 0 ;;
  esac
  return 1
}

valid_command_name() {
  printf '%s' "$1" | grep -qE '^[A-Za-z0-9][A-Za-z0-9._-]*$'
}

version_ok() {
  awk -v have="$1" -v need="$2" 'BEGIN { n=split(have,a,"."); m=split(need,b,"."); for (i=1;i<=m;i++) { if ((a[i]+0) > (b[i]+0)) exit 0; if ((a[i]+0) < (b[i]+0)) exit 1 } exit 0 }'
}

inventory_has_name() {
  awk -F'|' -v c="$1" 'function trim(s){gsub(/^[ \t]+|[ \t]+$/,"",s);return s} /^\|/ && trim($2)==c {found=1} END{exit !found}' "$inv"
}

check_inventory() {
  if awk -F'|' '
    function trim(s){gsub(/^[ \t]+|[ \t]+$/,"",s);return s}
    BEGIN { want[1]="Name"; want[2]="Class"; want[3]="Scope"; want[4]="Declared in"; want[5]="Purpose"; want[6]="License"; want[7]="Network"; want[8]="Approved"; found=0; bad=0 }
    /^\|/ {
      if (found==0 && trim($2)=="Name") {
        found=1
        n=NF-2
        if (n != 8) { printf "%d\texpected 8 columns, found %d\n", NR, n; bad=1 }
        for (i=1;i<=8;i++) { if (trim($(i+1)) != want[i]) { printf "%d\tcolumn %d is \"%s\", expected \"%s\"\n", NR, i, trim($(i+1)), want[i]; bad=1 } }
        next
      }
      if (found==1 && trim($2) ~ /^:?-+:?$/) next
      if (found==1 && trim($2)!="") {
        n=NF-2
        if (n != 8) { printf "%d\texpected 8 columns, found %d\n", NR, n; bad=1 }
      }
    }
    END { if (found==0) { printf "0\tno header row with the eight columns\n"; exit 1 } exit bad }
  ' "$inv" >"$TMP_CHECK/inv.err"; then
    return 0
  fi
  while IFS='	' read -r ln msg; do
    [ -n "$msg" ] || continue
    printf '%s:%s: %s\n' "$inv" "$ln" "$msg" >&2
  done <"$TMP_CHECK/inv.err"
  fail=1
  return 1
}

parse_shell() {
  funcs=$(awk '
    /^[ \t]*(function[ \t]+)?[A-Za-z_][A-Za-z0-9_]*[ \t]*\(\)/ {
      name=$0
      sub(/^[ \t]*(function[ \t]+)?/,"",name)
      sub(/[ \t(].*/,"",name)
      print name
    }
  ' "$1")
  awk -v funcs="$funcs" '
    function trim(s){sub(/^[ \t\r]+/,"",s);sub(/[ \t\r]+$/,"",s);return s}
    function mask(s,   out,i,c,d) {
      out=""
      for (i=1;i<=length(s);i++) {
        c=substr(s,i,1)
        if (insq) { if (c=="\047") insq=0; continue }
        if (indq) {
          if (c=="\042") { indq=0; continue }
          if (c=="$" && substr(s,i+1,1)=="(") {
            out=out "$("; i++; d=1
            while (i<length(s) && d>0) {
              i++; c=substr(s,i,1)
              if (c=="(") d++
              else if (c==")") d--
              if (d>0) out=out c
            }
            continue
          }
          continue
        }
        if (c=="\047") { insq=1; continue }
        if (c=="\042") { indq=1; continue }
        out=out c
      }
      return out
    }
    BEGIN { if (funcs != "") { n=split(funcs,F,"\n"); for (i=1;i<=n;i++) is_func[F[i]]=1 } }
    {
      if (inhere) { if (trim($0)==heredelim) inhere=0; next }
      t=trim($0)
      if (t ~ /^#/) next
      orig=$0
      $0=mask($0)
      t=trim($0)
      if (t=="") next
      # A case arm may be "pattern) command" or "a | b) command"; the pattern
      # list is not a command position, so it is dropped before the split.
      if (t ~ /^[^()$]*\)([ \t]|$)/) sub(/^[^()$]*\)[ \t]*/,"",t)
      if (t=="") next
      gsub(/\|\|/,"\n",t); gsub(/&&/,"\n",t); gsub(/\|/,"\n",t); gsub(/;/,"\n",t); gsub(/\$\(/,"\n",t)
      n=split(t,parts,"\n")
      for (i=1;i<=n;i++) {
        p=trim(parts[i])
        while (p ~ /^[A-Za-z_][A-Za-z0-9_]*=[^ \t]+[ \t]+/) sub(/^[A-Za-z_][A-Za-z0-9_]*=[^ \t]+[ \t]+/,"",p)
        while (p ~ /^(!|if|then|elif|else|while|until|do|time)[ \t]+/) sub(/^(!|if|then|elif|else|while|until|do|time)[ \t]+/,"",p)
        split(p,w,/[ \t]+/)
        c=w[1]
        if (c != "" && !(c in is_func)) print FILENAME":"FNR":"c
      }
      if ($0 ~ /<</ && match(orig,/<<-?[\047\042]?[A-Za-z_][A-Za-z0-9_]*[\047\042]?/)) {
        s=substr(orig,RSTART,RLENGTH); gsub(/^<<-?/,"",s); gsub(/[\047\042]/,"",s)
        heredelim=s; inhere=1
      }
    }
  ' "$1"
}

parse_make() {
  awk '
    function trim(s){sub(/^[ \t\r]+/,"",s);sub(/[ \t\r]+$/,"",s);return s}
    function mask(s,   out,i,c,d) {
      out=""
      for (i=1;i<=length(s);i++) {
        c=substr(s,i,1)
        if (insq) { if (c=="\047") insq=0; continue }
        if (indq) {
          if (c=="\042") { indq=0; continue }
          if (c=="$" && substr(s,i+1,1)=="(") {
            out=out "$("; i++; d=1
            while (i<length(s) && d>0) {
              i++; c=substr(s,i,1)
              if (c=="(") d++
              else if (c==")") d--
              if (d>0) out=out c
            }
            continue
          }
          continue
        }
        if (c=="\047") { insq=1; continue }
        if (c=="\042") { indq=1; continue }
        out=out c
      }
      return out
    }
    /^\t/ {
      t=$0; sub(/^\t+/,"",t); t=mask(t); t=trim(t)
      if (t=="") next
      if (t ~ /\)$/ && t !~ /[($]/) next
      gsub(/\|\|/,"\n",t); gsub(/&&/,"\n",t); gsub(/\|/,"\n",t); gsub(/;/,"\n",t)
      n=split(t,parts,"\n")
      for (i=1;i<=n;i++) {
        p=trim(parts[i])
        while (p ~ /^[A-Za-z_][A-Za-z0-9_]*=[^ \t]+[ \t]+/) sub(/^[A-Za-z_][A-Za-z0-9_]*=[^ \t]+[ \t]+/,"",p)
        split(p,w,/[ \t]+/)
        c=w[1]
        if (c != "") print "Makefile:"FNR":"c
      }
    }
  ' "$1"
}

check_candidates() {
  while IFS=: read -r file line cmd; do
    [ -n "$cmd" ] || continue
    valid_command_name "$cmd" || continue
    is_shell_builtin "$cmd" && continue
    if ! inventory_has_name "$cmd"; then
      printf '%s:%s: %s is used but not declared in %s\n' "$file" "$line" "$cmd" "$inv" >&2
      fail=1
    fi
  done
}

check_commands() {
  for f in bin/aii scripts/*.sh; do
    [ -f "$f" ] || continue
    parse_shell "$f" >"$TMP_CHECK/cands"
    check_candidates <"$TMP_CHECK/cands"
  done
  if [ -f Makefile ]; then
    parse_make Makefile >"$TMP_CHECK/cands"
    check_candidates <"$TMP_CHECK/cands"
  fi
}

check_tools() {
  [ -f tools.txt ] || return 0
  ln=0
  while IFS=' ' read -r name minimum _url _sha || [ -n "$name" ]; do
    ln=$((ln + 1))
    [ -n "$name" ] || continue
    if [ "${name#\#}" != "$name" ]; then
      continue
    fi
    [ -n "$minimum" ] || continue
    if ! command -v "$name" >/dev/null 2>&1; then
      printf 'tools.txt:%s: %s is not installed\n' "$ln" "$name" >&2
      fail=1
      continue
    fi
    have=$("$name" --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -n1 || true)
    if [ -z "$have" ] || ! version_ok "$have" "$minimum"; then
      printf 'tools.txt:%s: %s %s does not satisfy the minimum %s\n' "$ln" "$name" "${have:-unknown}" "$minimum" >&2
      fail=1
    fi
  done <tools.txt
}

scan_floating() {
  awk '{
    rest=$0
    while (match(rest, /uses:[ \t]*[\047\042]?[A-Za-z0-9._-]+\/[A-Za-z0-9._-]+@[^ \t\047\042]+/)) {
      s=substr(rest,RSTART,RLENGTH)
      sub(/.*uses:[ \t]*[\047\042]?/,"",s)
      ref=s; sub(/^[^@]*@/,"",ref)
      repo=s; sub(/@.*/,"",repo)
      owner=repo; sub(/\/.*/,"",owner)
      if (owner=="actions" || owner=="github") {
        if (ref !~ /^v[0-9]+$/ && (ref !~ /^[0-9a-f]+$/ || length(ref) != 40)) print FILENAME ":" FNR "|" repo
      } else if (ref !~ /^[0-9a-f]+$/ || length(ref) != 40) {
        print FILENAME ":" FNR "|" repo
      }
      rest=substr(rest,RSTART+RLENGTH)
    }
    rest=$0
    while (match(rest, /[A-Za-z0-9][A-Za-z0-9._\/-]*:[A-Za-z0-9._-]*latest/)) {
      s=substr(rest,RSTART,RLENGTH)
      print FILENAME ":" FNR "|" s
      rest=substr(rest,RSTART+RLENGTH)
    }
  }' "$1"
}

check_floating() {
  : >"$TMP_CHECK/floating"
  for f in .github/workflows/*.yml .github/workflows/*.yaml Dockerfile; do
    [ -f "$f" ] || continue
    scan_floating "$f" >>"$TMP_CHECK/floating"
  done
  for f in scripts/*.sh; do
    [ -f "$f" ] || continue
    scan_floating "$f" >>"$TMP_CHECK/floating"
  done
  while IFS='|' read -r loc token; do
    [ -n "$token" ] || continue
    if ! grep -Fq -- "$token" "$inv"; then
      printf '%s: %s is not pinned to a full commit SHA and is absent from %s; pin it or add it with allow-floating\n' "$loc" "$token" "$inv" >&2
      fail=1
      continue
    fi
    if ! grep -F -- "$token" "$inv" | grep -q 'allow-floating'; then
      printf '%s: %s is not pinned to a full commit SHA and is not marked allow-floating in %s\n' "$loc" "$token" "$inv" >&2
      fail=1
    fi
  done <"$TMP_CHECK/floating"
}

# A key that reads as a single token is matched as a whole token, so that
# "install" does not resolve through "install-tools". Keys with spaces or
# other separators are matched literally.
declared_in_key_present() {
  case "$2" in
    *[!A-Za-z0-9_.-]*) grep -Fq -- "$2" "$1" ;;
    *) tr -cs 'A-Za-z0-9_.-' '\n' <"$1" | grep -Fxq -- "$2" ;;
  esac
}

check_declared_in() {
  awk -F'|' 'function trim(s){gsub(/^[ \t]+|[ \t]+$/,"",s);return s} /^\|/ { if (trim($2)=="Name") next; if (trim($2) ~ /^:?-+:?$/) next; if (trim($2)=="") next; print NR "|" trim($5) }' "$inv" >"$TMP_CHECK/decl"
  while IFS='|' read -r ln decl; do
    [ -n "$decl" ] || continue
    path=${decl%%:*}
    key=${decl#*:}
    if [ "$path" = "$decl" ]; then
      printf '%s:%s: Declared in has no ":" separator: %s\n' "$inv" "$ln" "$decl" >&2
      fail=1
      continue
    fi
    if [ -z "$key" ]; then
      printf '%s:%s: Declared in has an empty key: %s\n' "$inv" "$ln" "$decl" >&2
      fail=1
      continue
    fi
    if [ ! -f "$path" ]; then
      printf '%s:%s: Declared in file not found: %s\n' "$inv" "$ln" "$path" >&2
      fail=1
      continue
    fi
    if ! declared_in_key_present "$path" "$key"; then
      printf '%s:%s: Declared in key not found in %s: %s\n' "$inv" "$ln" "$path" "$key" >&2
      fail=1
    fi
  done <"$TMP_CHECK/decl"
}

if [ -f "$inv" ]; then
  if check_inventory; then
    check_commands
    check_floating
    check_declared_in
  fi
else
  if [ -e bin/aii ] || [ -d scripts ] || [ -f Makefile ] || [ -f tools.txt ] || [ -d .github/workflows ]; then
    printf '%s:0: inventory file is missing\n' "$inv" >&2
    fail=1
  fi
fi

check_tools

if [ "$fail" -ne 0 ]; then
  exit 1
fi
exit 0
