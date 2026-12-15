#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

is_wsl() {
  grep -qiE '(microsoft|wsl)' /proc/version 2>/dev/null || [[ -n "${WSL_DISTRO_NAME:-}" ]]
}

find_windows_godot_in_wsl() {
  local candidates=()
  if [[ -n "${GODOT_EXE_WIN:-}" ]]; then
    candidates+=("$GODOT_EXE_WIN")
  fi
  candidates+=(
    "/mnt/x/Pi/tools/godot_win64/Godot_v4.7.2-stable_win64.exe"
  )
  if command -v cmd.exe >/dev/null 2>&1 && command -v wslpath >/dev/null 2>&1; then
    local win_profile
    win_profile="$(cmd.exe /c "echo %USERPROFILE%" 2>/dev/null | tr -d '\r' || true)"
    if [[ -n "$win_profile" ]]; then
      local wsl_profile
      wsl_profile="$(wslpath -u "$win_profile" 2>/dev/null || true)"
      if [[ -n "$wsl_profile" ]]; then
        candidates+=("$wsl_profile/Downloads/Godot_v4.7.2-stable_win64.exe")
      fi
    fi
  fi

  local c
  for c in "${candidates[@]}"; do
    if [[ -f "$c" ]]; then
      printf '%s\n' "$c"
      return 0
    fi
  done
  return 1
}

MODE="${1:-}"
if [[ $# -gt 0 ]]; then
  shift
fi

if [[ -z "$MODE" ]]; then
  echo "============================================================"
  echo "  WONDERFORGE : GENESIS + THE IMPOSSIBLE ALMANAC (WSL / Linux)"
  echo "============================================================"
  echo "  [1] Play WonderForge Genesis - Creator (Recommended)"
  echo "  [2] Play WonderForge Genesis - Explorer (Pi 4B Quality Preview)"
  echo "  [3] Play WonderForge Genesis - Ultra (Forward+ Renderer)"
  echo "  [4] Launch The Impossible Almanac Expansion Directly"
  echo "  [5] Open Project in Godot Editor"
  echo "  [Q] Quit"
  echo
  read -r -p "Choose an option [1-5, default 1]: " choice
  choice="${choice:-1}"
  case "$choice" in
    1) MODE="creator" ;;
    2) MODE="explorer" ;;
    3) MODE="ultra" ;;
    4) MODE="almanac" ;;
    5) MODE="editor" ;;
    [Qq]) exit 0 ;;
    *) MODE="creator" ;;
  esac
fi

GODOT_BIN=""
USE_WIN_INTEROP=0

if [[ -n "${GODOT_EXE:-}" && -x "${GODOT_EXE}" ]]; then
  GODOT_BIN="$GODOT_EXE"
  [[ "$GODOT_BIN" == *.exe ]] && USE_WIN_INTEROP=1
elif is_wsl && [[ "${WONDERFORGE_WSL_NATIVE:-0}" != "1" ]]; then
  if GODOT_BIN="$(find_windows_godot_in_wsl)"; then
    USE_WIN_INTEROP=1
  elif command -v godot >/dev/null 2>&1; then
    GODOT_BIN="$(command -v godot)"
  fi
elif command -v godot >/dev/null 2>&1; then
  GODOT_BIN="$(command -v godot)"
fi

if [[ -z "$GODOT_BIN" ]]; then
  echo "Error: Could not find Godot 4.7.2 in WSL/Linux or Windows interop." >&2
  echo "Expected /mnt/x/Pi/tools/godot_win64/Godot_v4.7.2-stable_win64.exe or 'godot' on PATH." >&2
  echo "You can also set GODOT_EXE=/path/to/godot." >&2
  exit 1
fi

# Prefer console wrapper when --headless is requested on Windows interop so stdout/stderr stream cleanly.
if [[ "$USE_WIN_INTEROP" -eq 1 ]]; then
  for arg in "$@"; do
    if [[ "$arg" == "--headless" ]]; then
      CONSOLE_BIN="${GODOT_BIN%.exe}_console.exe"
      if [[ -f "$CONSOLE_BIN" ]]; then
        GODOT_BIN="$CONSOLE_BIN"
      fi
      break
    fi
  done
  TARGET_PATH="$(wslpath -w "$PROJECT_DIR")"
else
  TARGET_PATH="$PROJECT_DIR"
fi

echo "Launching [$MODE] via: $GODOT_BIN"

case "$MODE" in
  creator)
    exec "$GODOT_BIN" --rendering-method gl_compatibility --path "$TARGET_PATH" "$@" -- --quality=creato
    ;;
  explorer)
    exec "$GODOT_BIN" --rendering-method gl_compatibility --path "$TARGET_PATH" "$@" -- --quality=explore
    ;;
  ultra)
    exec "$GODOT_BIN" --rendering-method forward_plus --path "$TARGET_PATH" "$@" -- --quality=ultra
    ;;
  almanac)
    exec "$GODOT_BIN" --rendering-method gl_compatibility --path "$TARGET_PATH" "$@" res://expansions/impossible_almanac/scenes/AlmanacMain.tscn -- --quality=creato
    ;;
  editor)
    exec "$GODOT_BIN" --path "$TARGET_PATH" "$@" --edito
    ;;
  *)
    echo "Unknown mode '$MODE'. Use: creator | explorer | ultra | almanac | editor" >&2
    exit 2
    ;;
esac
