#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRATCH_ROOT="${TMPDIR:-/tmp}"
if [ -d /tmp/opencode ]; then
  SCRATCH_ROOT=/tmp/opencode
fi
TEST_DIR="$(mktemp -d "$SCRATCH_ROOT/mail-assistant-install.XXXXXX")"
trap 'rm -rf -- "$TEST_DIR"' EXIT

export HOME="$TEST_DIR/home with spaces"
unset XDG_CONFIG_HOME
mkdir -p "$HOME"

# Run from an unrelated directory to verify checkout-relative source discovery.
cd "$TEST_DIR"
INSTALLER="$ROOT_DIR/install.sh"
SOURCE_DIR="$ROOT_DIR/skills/mail-assistant"

expect_link() {
  [ -L "$1" ] && [ "$(readlink "$1")" = "$SOURCE_DIR" ]
}

expect_failure() {
  if "$INSTALLER" "$@" </dev/null >"$TEST_DIR/failure.log" 2>&1; then
    printf 'Expected installer failure for: %s\n' "$*" >&2
    exit 1
  fi
}

bash -n "$INSTALLER"
"$INSTALLER" claude
expect_link "$HOME/.claude/skills/mail-assistant"
[ ! -e "$HOME/.config/opencode/skills/mail-assistant" ]
"$INSTALLER" claude >"$TEST_DIR/repeat.log"
grep -q 'Already installed:' "$TEST_DIR/repeat.log"

"$INSTALLER" opencode
expect_link "$HOME/.config/opencode/skills/mail-assistant"
"$INSTALLER" all

export XDG_CONFIG_HOME="$TEST_DIR/custom config"
"$INSTALLER" opencode
expect_link "$XDG_CONFIG_HOME/opencode/skills/mail-assistant"

export HOME="$TEST_DIR/conflicts"
export XDG_CONFIG_HOME="$HOME/config"
mkdir -p "$HOME/.claude/skills" "$XDG_CONFIG_HOME/opencode/skills"
printf 'preserve me\n' >"$HOME/.claude/skills/mail-assistant"
expect_failure all
grep -qx 'preserve me' "$HOME/.claude/skills/mail-assistant"
expect_link "$XDG_CONFIG_HOME/opencode/skills/mail-assistant"

# Preserve broken symlinks, not only existing files.
export HOME="$TEST_DIR/broken link"
export XDG_CONFIG_HOME="$HOME/config"
mkdir -p "$XDG_CONFIG_HOME/opencode/skills"
ln -s "$TEST_DIR/nonexistent" "$XDG_CONFIG_HOME/opencode/skills/mail-assistant"
expect_failure opencode
[ "$(readlink "$XDG_CONFIG_HOME/opencode/skills/mail-assistant")" = "$TEST_DIR/nonexistent" ]

# Preserve directory installations too.
export XDG_CONFIG_HOME="$TEST_DIR/directory conflict"
mkdir -p "$XDG_CONFIG_HOME/opencode/skills/mail-assistant"
printf 'keep\n' >"$XDG_CONFIG_HOME/opencode/skills/mail-assistant/marker"
expect_failure opencode
grep -qx keep "$XDG_CONFIG_HOME/opencode/skills/mail-assistant/marker"

expect_failure unknown
expect_failure claude extra
expect_failure

# A detached installer must fail before creating any client directories.
mkdir -p "$TEST_DIR/incomplete checkout"
cp "$INSTALLER" "$TEST_DIR/incomplete checkout/install.sh"
export HOME="$TEST_DIR/missing source home"
INSTALLER="$TEST_DIR/incomplete checkout/install.sh"
expect_failure opencode
grep -q 'Missing skill:' "$TEST_DIR/failure.log"
[ ! -e "$HOME" ]

printf 'Installer tests passed.\n'
