#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/toml.sh
. "$ROOT/lib/toml.sh"
# shellcheck source=../lib/whitelist.sh
. "$ROOT/lib/whitelist.sh"

failures=0

assert_eq() {
  local label="$1" want="$2" got="$3"
  if [ "$want" = "$got" ]; then
    printf 'ok   %s\n' "$label"
  else
    printf 'FAIL %s\n  want: %s\n  got:  %s\n' "$label" "$want" "$got"
    failures=$((failures + 1))
  fi
}

assert_ok() {
  local label="$1"
  shift
  if "$@"; then
    printf 'ok   %s\n' "$label"
  else
    printf 'FAIL %s\n' "$label"
    failures=$((failures + 1))
  fi
}

assert_fail() {
  local label="$1"
  shift
  if "$@"; then
    printf 'FAIL %s (expected nonzero)\n' "$label"
    failures=$((failures + 1))
  else
    printf 'ok   %s\n' "$label"
  fi
}

CONFIG="$ROOT/conf/dotsync.toml"

assert_eq "sync.target" "staging" "$(toml_get "$CONFIG" sync target)"
assert_eq "first include" "bash/bashrc" "$(toml_list "$CONFIG" whitelist include | head -n 1)"
assert_eq "include count" "5" "$(toml_list "$CONFIG" whitelist include | wc -l | tr -d ' ')"
assert_eq "first ignore" "*.swp" "$(toml_list "$CONFIG" ignore paths | head -n 1)"
assert_eq "missing key" "" "$(toml_get "$CONFIG" sync nope || true)"
assert_eq "normalize dotted path" "vim/vimrc" "$(whitelist_normalize ./vim/vimrc/)"
assert_ok "exact match" whitelist_match "bash/bashrc" "bash/bashrc"
assert_fail "reject sibling" whitelist_match "bash/bashrc" "bash/bash_profile"
assert_ok "glob match" whitelist_match "bash/*" "bash/profile"
assert_ok "ignored suffix" whitelist_ignored "vim/vimrc.swp" "*.swp"
assert_fail "kept suffix" whitelist_ignored "vim/vimrc" "*.swp"

if [ "$failures" -ne 0 ]; then
  printf '\n%d assertion(s) failed\n' "$failures"
  exit 1
fi
printf '\nall assertions passed\n'
