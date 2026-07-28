# Dotfiles

A portable Bash, Zsh, Git, tmux, Vim, and Emacs baseline for current Linux and
macOS environments. The bootstrap is idempotent, does not use `sudo`, and does
not install packages or download code.

## Install

Requirements: Bash 3.2 or newer and standard Unix utilities.

```bash
git clone https://github.com/prayagupd/dotfiles.git "$HOME/.dotfiles"
cd "$HOME/.dotfiles"
./bootstrap.sh --dry-run
./bootstrap.sh
./bootstrap.sh --check
```

The installer creates symlinks from `$HOME` to this repository. Existing paths
are moved to:

```text
${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/backups/<UTC timestamp>-<pid>/
```

Running the installer again is safe. Pull repository changes to update linked
configuration immediately, then rerun `./bootstrap.sh` if the managed path list
has changed.

## Windows Terminal

From WSL, apply Windows Terminal's built-in Solarized Light scheme to the
default WSL profile:

```bash
./bootstrap.sh --windows-terminal
```

This updates Windows Terminal's `settings.json` through PowerShell and creates
a timestamped backup beside it. The operation is idempotent and preserves other
profiles and settings.

If Windows Terminal has multiple WSL profiles and the desired one is not the
default, select it by name:

```bash
WINDOWS_TERMINAL_PROFILE='Ubuntu-26.04' ./bootstrap.sh --windows-terminal
```

Use `--dry-run --windows-terminal` to preview the operation. Open a new terminal
tab after applying the setting.

## Local configuration

Keep machine-specific values and credentials out of this repository:

- Bash overrides: `~/.bashrc.local`
- Zsh overrides: `~/.zshrc.local`
- Git identity and signing: `~/.gitconfig.local`

Configure Git identity once per machine:

```bash
git config --file "$HOME/.gitconfig.local" user.name "Your Name"
git config --file "$HOME/.gitconfig.local" user.email "you@example.com"
```

Default workspace paths are defined in `constants.sh` and can be overridden by
exporting `CODE_SPACE`, `MUSIC_SPACE`, or `WORKSPACE` in the shell-local file.

## Managed configuration

The bootstrap manages shell startup, Git, tmux, Vim, and Emacs configuration.
Legacy Vundle and Leiningen assets remain in Git for compatibility but are not
installed by the bootstrap or loaded by the current Vim configuration.

## Verify

```bash
bash tests/bootstrap_test.sh
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(wslpath -w "$PWD/tests/windows_terminal_test.ps1")"
bash -n bootstrap.sh .bashrc .bash_profile .bash_aliases .bash_prompt constants.sh
```

When Zsh, Vim, tmux, or Emacs is installed, its native parser can provide an
additional local validation pass.
