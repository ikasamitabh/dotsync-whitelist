#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/whitelist.sh
. "$ROOT/lib/whitelist.sh"

failures=0

expect() {
  local want="$1" pattern="$2" path="$3"
  local got="no"
  if whitelist_match "$pattern" "$path"; then
    got="yes"
  fi
  if [ "$got" = "$want" ]; then
    printf 'ok   %s ~ %s\n' "$pattern" "$path"
  else
    printf 'FAIL %s ~ %s (want %s)\n' "$pattern" "$path" "$want"
    failures=$((failures + 1))
  fi
}

expect yes "bash/*" "bash/bashrc"
expect yes "bash/*" "./bash/profile"
expect no "bash/*" "vim/vimrc"
expect yes "*/vimrc" "vim/vimrc"
expect no "git/gitconfig" "git/gitconfig.local"

if [ "$failures" -ne 0 ]; then
  printf '%d glob case(s) failed\n' "$failures"
  exit 1
fi
printf 'glob cases passed\n'
