# shellcheck shell=bash
# Whitelist helpers shared by dotsync and its tests.

whitelist_normalize() {
  local path="$1"
  path="${path#./}"
  path="${path#/}"
  while [ "${path%/}" != "$path" ]; do
    path="${path%/}"
  done
  printf '%s\n' "$path"
}

whitelist_match() {
  local pattern="$1"
  local path
  path="$(whitelist_normalize "$2")"
  case "$path" in
    $pattern)
      return 0
      ;;
  esac
  return 1
}

whitelist_expand() {
  local root="$1" pattern="$2" match
  for match in "$root"/$pattern; do
    if [ -e "$match" ]; then
      printf '%s\n' "${match#"$root"/}"
    fi
  done
}

whitelist_ignored() {
  local path="$1"
  local pattern
  shift
  for pattern in "$@"; do
    case "$path" in
      $pattern)
        return 0
        ;;
    esac
  done
  return 1
}
