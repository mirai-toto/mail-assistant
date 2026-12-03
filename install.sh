#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$ROOT_DIR/skills/mail-assistant"
CLAUDE_DIR="$HOME/.claude/skills"
OPENCODE_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/opencode/skills"

install_skill() {
  local target_dir="$1"
  local destination="$target_dir/mail-assistant"

  mkdir -p "$target_dir"
  if [ -L "$destination" ] && [ "$(readlink "$destination")" = "$SOURCE_DIR" ]; then
    printf 'Already installed: %s\n' "$destination"
  elif [ -e "$destination" ] || [ -L "$destination" ]; then
    printf 'Conflict: %s already exists; leaving it untouched.\n' "$destination" >&2
    return 1
  else
    ln -s "$SOURCE_DIR" "$destination"
    printf 'Installed: %s -> %s\n' "$destination" "$SOURCE_DIR"
  fi
}

choose_target() {
  local target="${1:-}"
  if [ -n "$target" ]; then
    printf '%s\n' "$target"
    return
  fi
  if [ ! -t 0 ]; then
    printf 'Specify a target in non-interactive use: claude, opencode, or all.\n' >&2
    return 1
  fi
  printf 'Select target: 1) Claude Code  2) OpenCode  3) Both: ' >&2
  local choice
  read -r choice
  case "$choice" in
    1) printf 'claude\n' ;;
    2) printf 'opencode\n' ;;
    3) printf 'all\n' ;;
    *) printf 'Invalid choice\n' >&2; return 1 ;;
  esac
}

main() {
  local target
  local result=0
  if [ "$#" -gt 1 ]; then
    printf 'Usage: %s [claude|opencode|all]\n' "$0" >&2
    return 1
  fi
  [ -f "$SOURCE_DIR/SKILL.md" ] || { printf 'Missing skill: %s\n' "$SOURCE_DIR" >&2; return 1; }
  target="$(choose_target "${1:-}")"
  case "$target" in
    claude) install_skill "$CLAUDE_DIR" ;;
    opencode) install_skill "$OPENCODE_DIR" ;;
    all)
      install_skill "$CLAUDE_DIR" || result=1
      install_skill "$OPENCODE_DIR" || result=1
      return "$result"
      ;;
    *) printf 'Unknown target: %s (use claude, opencode, or all)\n' "$target" >&2; return 1 ;;
  esac
}

main "$@"
