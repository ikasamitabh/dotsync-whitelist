# shellcheck shell=bash
# Flat TOML reader for dotsync config files.
# Handles [section] headers, "quoted" strings, and single-line arrays.

toml_trim() {
  local value="$1"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  printf '%s\n' "$value"
}

toml_get() {
  local file="$1" section="$2" key="$3"
  local line current="" name value
  [ -r "$file" ] || return 1
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%%#*}"
    line="$(toml_trim "$line")"
    if [ -z "$line" ]; then
      continue
    fi
    case "$line" in
      \[*\])
        current="${line#\[}"
        current="${current%\]}"
        continue
        ;;
      *=*)
        name="$(toml_trim "${line%%=*}")"
        value="$(toml_trim "${line#*=}")"
        ;;
      *)
        continue
        ;;
    esac
    if [ "$current" = "$section" ] && [ "$name" = "$key" ]; then
      value="${value%\"}"
      value="${value#\"}"
      printf '%s\n' "$value"
      return 0
    fi
  done < "$file"
  return 1
}

toml_list() {
  local file="$1" section="$2" key="$3"
  local raw item
  raw="$(toml_get "$file" "$section" "$key")" || return 1
  raw="${raw#[}"
  raw="${raw%]}"
  local IFS=','
  for item in $raw; do
    item="$(toml_trim "$item")"
    item="${item%\"}"
    item="${item#\"}"
    if [ -n "$item" ]; then
      printf '%s\n' "$item"
    fi
  done
  return 0
}
