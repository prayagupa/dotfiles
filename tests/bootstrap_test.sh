#!/usr/bin/env bash

set -Eeuo pipefail

readonly REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
readonly TEST_HOME="$(mktemp -d)"
trap 'rm -rf "$TEST_HOME"' EXIT

export HOME="$TEST_HOME/home"
export XDG_STATE_HOME="$TEST_HOME/state"
mkdir -p "$HOME"
printf 'legacy bashrc\n' > "$HOME/.bashrc"

"$REPO_DIR/bootstrap.sh" --dry-run >/dev/null
[[ ! -L "$HOME/.bashrc" ]]

"$REPO_DIR/bootstrap.sh" >/dev/null
"$REPO_DIR/bootstrap.sh" --check >/dev/null
"$REPO_DIR/bootstrap.sh" >/dev/null

[[ -L "$HOME/.bashrc" ]]
[[ "$(readlink "$HOME/.bashrc")" == "$REPO_DIR/.bashrc" ]]

readonly BACKUP_FILE="$(find "$XDG_STATE_HOME/dotfiles/backups" -type f -name .bashrc -print -quit)"
[[ -n "$BACKUP_FILE" ]]
[[ "$(cat "$BACKUP_FILE")" == 'legacy bashrc' ]]
[[ "$(find "$XDG_STATE_HOME/dotfiles/backups" -type f -name .bashrc | wc -l)" -eq 1 ]]

if "$REPO_DIR/bootstrap.sh" --unknown >/dev/null 2>&1; then
  printf 'expected an unknown option to fail\n' >&2
  exit 1
fi

printf 'bootstrap test: passed\n'