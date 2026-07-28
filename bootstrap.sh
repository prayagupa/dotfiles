#!/usr/bin/env bash

set -Eeuo pipefail
IFS=$'\n\t'

readonly DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
readonly STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
readonly BACKUP_ROOT="$STATE_HOME/dotfiles/backups"
readonly BACKUP_DIR="$BACKUP_ROOT/$(date -u +%Y%m%dT%H%M%SZ)-$$"

readonly MANAGED_PATHS=(
   .bash_aliases
   .bash_profile
   .bash_prompt
   .bashrc
   .emacs.d
   .gitconfig
   .tmux.conf
   .vimrc
   .zshrc
   constants.sh
)

DRY_RUN=false
MODE=install
CONFIGURE_WINDOWS_TERMINAL=false
backup_created=false

usage() {
   cat <<'EOF'
Usage: ./bootstrap.sh [--dry-run] [--check] [--windows-terminal] [--help]

Create symlinks in $HOME for the dotfiles managed by this repository.
Existing files are moved to $XDG_STATE_HOME/dotfiles/backups first.

Options:
   --dry-run          Print the changes without modifying files.
   --check            Verify that every managed dotfile points to this repository.
   --windows-terminal Also apply Solarized Light to the Windows Terminal WSL profile.
   --help             Show this help text.
EOF
}

log() {
   printf '[dotfiles] %s\n' "$*"
}

fail() {
   printf '[dotfiles] error: %s\n' "$*" >&2
   exit 1
}

validate_environment() {
   [[ -n "${HOME:-}" && "$HOME" != / ]] || fail 'HOME must point to a user directory'
   [[ -d "$DOTFILES_DIR" ]] || fail "repository not found: $DOTFILES_DIR"
}

is_current_link() {
   local source=$1
   local target=$2

   [[ -L "$target" && "$(readlink "$target")" == "$source" ]]
}

ensure_backup_dir() {
   if $backup_created; then
      return
   fi

   if $DRY_RUN; then
      log "would create backup directory $BACKUP_DIR"
   else
      mkdir -p "$BACKUP_DIR"
   fi
   backup_created=true
}

install_path() {
   local name=$1
   local source="$DOTFILES_DIR/$name"
   local target="$HOME/$name"

   [[ -e "$source" || -L "$source" ]] || fail "managed source is missing: $source"

   if is_current_link "$source" "$target"; then
      log "ok $target"
      return
   fi

   if [[ -e "$target" || -L "$target" ]]; then
      ensure_backup_dir
      if $DRY_RUN; then
         log "would move $target to $BACKUP_DIR/$name"
      else
         mv "$target" "$BACKUP_DIR/$name"
      fi
   fi

   if $DRY_RUN; then
      log "would link $target -> $source"
   else
      ln -s "$source" "$target"
      log "linked $target -> $source"
   fi
}

check_path() {
   local name=$1
   local source="$DOTFILES_DIR/$name"
   local target="$HOME/$name"

   if is_current_link "$source" "$target"; then
      log "ok $target"
      return 0
   fi

   printf '[dotfiles] missing or unmanaged: %s\n' "$target" >&2
   return 1
}

configure_windows_terminal() {
   local script="$DOTFILES_DIR/windows-terminal.ps1"
   local windows_script
   local profile="${WINDOWS_TERMINAL_PROFILE:-}"
   local command_args

   command -v powershell.exe >/dev/null 2>&1 ||
      fail '--windows-terminal requires Windows PowerShell from WSL'
   command -v wslpath >/dev/null 2>&1 ||
      fail '--windows-terminal requires wslpath'
   [[ -f "$script" ]] || fail "Windows Terminal configurator is missing: $script"

   windows_script=$(wslpath -w "$script")
   command_args=(
      powershell.exe
      -NoProfile
      -NonInteractive
      -ExecutionPolicy Bypass
      -File "$windows_script"
      -ColorScheme 'Solarized Light'
   )
   if [[ -n "$profile" ]]; then
      command_args+=(-ProfileName "$profile")
   fi

   if $DRY_RUN; then
      log 'would apply Solarized Light to the Windows Terminal WSL profile'
   else
      "${command_args[@]}"
   fi
}

parse_args() {
   while (($# > 0)); do
      case $1 in
         --dry-run)
            DRY_RUN=true
            ;;
         --check)
            MODE=check
            ;;
         --windows-terminal)
            CONFIGURE_WINDOWS_TERMINAL=true
            ;;
         --help|-h)
            usage
            exit 0
            ;;
         *)
            usage >&2
            fail "unknown option: $1"
            ;;
      esac
      shift
   done
}

main() {
   local path
   local status=0

   parse_args "$@"
   validate_environment

   for path in "${MANAGED_PATHS[@]}"; do
      if [[ "$MODE" == check ]]; then
         check_path "$path" || status=1
      else
         install_path "$path"
      fi
   done

   if $backup_created; then
      log "backup: $BACKUP_DIR"
   fi

   if $CONFIGURE_WINDOWS_TERMINAL; then
      configure_windows_terminal
   fi

   return "$status"
}

main "$@"
