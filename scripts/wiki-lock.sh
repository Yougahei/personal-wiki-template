#!/usr/bin/env bash
# Per-file advisory lock for personal-wiki mutations.

set -euo pipefail

VAULT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
META_DIR="${VAULT_ROOT}/.vault-meta"
LOCK_DIR="${META_DIR}/locks"
STALE_AFTER_SEC=60

usage() {
  cat <<'USAGE'
Usage:
  scripts/wiki-lock.sh acquire <vault-relative-path> [--stale-after-sec N]
  scripts/wiki-lock.sh release <vault-relative-path>
  scripts/wiki-lock.sh peek <vault-relative-path>
  scripts/wiki-lock.sh list
  scripts/wiki-lock.sh clear-stale [--max-age N]
USAGE
}

die() {
  echo "ERR: $*" >&2
  exit 2
}

sha1_of() {
  if command -v sha1sum >/dev/null 2>&1; then
    printf '%s' "$1" | sha1sum | awk '{print $1}'
  else
    printf '%s' "$1" | shasum -a 1 | awk '{print $1}'
  fi
}

now_epoch() {
  date +%s
}

ensure_dirs() {
  mkdir -p "$LOCK_DIR"
}

validate_path() {
  local path="$1"
  [ -n "$path" ] || die "path cannot be empty"
  case "$path" in
    /*) die "path must be vault-relative: $path" ;;
    *..*) die "path may not contain '..': $path" ;;
    *$'\n'*|*$'\r'*) die "path may not contain newlines: $path" ;;
  esac
}

lock_file_for() {
  local path="$1"
  printf '%s/%s.lock' "$LOCK_DIR" "$(sha1_of "$path")"
}

read_lock() {
  local lock_file="$1"
  [ -f "$lock_file" ] || return 1
  head -1 "$lock_file" 2>/dev/null || true
}

cmd_acquire() {
  local path="$1"
  validate_path "$path"
  ensure_dirs
  local lock_file now existing epoch age
  lock_file="$(lock_file_for "$path")"
  now="$(now_epoch)"

  if (set -o noclobber; printf '%s %s %s\n' "$$" "$now" "$path" > "$lock_file") 2>/dev/null; then
    return 0
  fi

  existing="$(read_lock "$lock_file" || true)"
  epoch="$(printf '%s' "$existing" | awk '{print $2}')"
  case "$epoch" in
    ''|*[!0-9]*) age=$((STALE_AFTER_SEC + 1)) ;;
    *) age=$((now - epoch)) ;;
  esac

  if [ "$age" -gt "$STALE_AFTER_SEC" ]; then
    rm -f "$lock_file"
    if (set -o noclobber; printf '%s %s %s\n' "$$" "$now" "$path" > "$lock_file") 2>/dev/null; then
      return 0
    fi
  fi

  return 75
}

cmd_release() {
  local path="$1"
  validate_path "$path"
  ensure_dirs
  rm -f "$(lock_file_for "$path")"
}

cmd_peek() {
  local path="$1"
  validate_path "$path"
  ensure_dirs
  local lock_file existing now epoch age
  lock_file="$(lock_file_for "$path")"
  existing="$(read_lock "$lock_file" || true)"
  if [ -z "$existing" ]; then
    echo "unheld $path"
    return 0
  fi
  now="$(now_epoch)"
  epoch="$(printf '%s' "$existing" | awk '{print $2}')"
  case "$epoch" in
    ''|*[!0-9]*) age="unknown" ;;
    *) age=$((now - epoch)) ;;
  esac
  echo "held age=${age} ${existing}"
}

cmd_list() {
  ensure_dirs
  local now lock_file line epoch age
  now="$(now_epoch)"
  find "$LOCK_DIR" -type f -name '*.lock' -print 2>/dev/null | sort | while read -r lock_file; do
    line="$(read_lock "$lock_file" || true)"
    [ -n "$line" ] || continue
    epoch="$(printf '%s' "$line" | awk '{print $2}')"
    case "$epoch" in
      ''|*[!0-9]*) age="unknown" ;;
      *) age=$((now - epoch)) ;;
    esac
    printf 'age=%s %s\n' "$age" "$line"
  done
}

cmd_clear_stale() {
  ensure_dirs
  local max_age="${1:-3600}" now count lock_file line epoch age
  now="$(now_epoch)"
  count=0
  find "$LOCK_DIR" -type f -name '*.lock' -print 2>/dev/null | while read -r lock_file; do
    line="$(read_lock "$lock_file" || true)"
    epoch="$(printf '%s' "$line" | awk '{print $2}')"
    case "$epoch" in
      ''|*[!0-9]*) rm -f "$lock_file"; count=$((count + 1)); echo "$count" > "${META_DIR}/.clear-stale.count" ;;
      *) age=$((now - epoch)); if [ "$age" -gt "$max_age" ]; then rm -f "$lock_file"; count=$((count + 1)); echo "$count" > "${META_DIR}/.clear-stale.count"; fi ;;
    esac
  done
  if [ -f "${META_DIR}/.clear-stale.count" ]; then
    cat "${META_DIR}/.clear-stale.count"
    rm -f "${META_DIR}/.clear-stale.count"
  else
    echo 0
  fi
}

cmd="${1:-}"
[ -n "$cmd" ] || { usage; exit 2; }
shift || true

while [ $# -gt 0 ]; do
  case "${2:-}" in
    --stale-after-sec)
      STALE_AFTER_SEC="${3:-}"
      shift 2
      ;;
    *)
      break
      ;;
  esac
done

case "$cmd" in
  acquire) [ $# -ge 1 ] || die "missing path"; cmd_acquire "$1" ;;
  release) [ $# -ge 1 ] || die "missing path"; cmd_release "$1" ;;
  peek) [ $# -ge 1 ] || die "missing path"; cmd_peek "$1" ;;
  list) cmd_list ;;
  clear-stale)
    max_age=3600
    if [ "${1:-}" = "--max-age" ]; then
      max_age="${2:-3600}"
    fi
    cmd_clear_stale "$max_age"
    ;;
  -h|--help|help) usage ;;
  *) usage; exit 2 ;;
esac

