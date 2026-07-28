alias ..='cd ..'
alias ...='cd ../..'
alias c='clear'
alias grep='grep --color=auto'
alias la='ls -A'
alias ll='ls -alh'

alias ga='git add'
alias gb='git branch'
alias gc='git commit'
alias gcb='git switch -c'
alias gd='git diff'
alias gl='git log --graph --decorate --oneline --all'
alias gp='git push'
alias gpl='git pull --ff-only'
alias gs='git status --short --branch'
alias gst='git stash push'
alias gsw='git switch'

# Compatibility with the most useful names from the previous configuration.
alias gBranchNameCurrent='git branch --show-current'
alias gBranchesLocal='git branch'
alias gBranchesRemote='git branch --remotes'
alias gCheckout='git restore'
alias gClone='git clone'
alias gCommit='git commit'
alias gConflictedFiles='git diff --name-only --diff-filter=U'
alias gCreateLocalBranch='git switch --create'
alias gDiff='git diff --word-diff=color'
alias gRemoteUpdate='git remote update --prune'
alias gShow='git show'
alias gStash='git stash push'
alias gStashDrop='git stash drop'
alias gStashPop='git stash pop'
alias gStashShow='git stash show --patch'

alias diskspaceUsage='df -h'
alias fileSpaceUsage='du -h -d 1'
alias kernelVersion='uname -r'
alias letscode='cd "$CODE_SPACE"'
alias letsmusic='cd "$MUSIC_SPACE"'

mkcd() {
  [[ $# -eq 1 ]] || {
    printf 'usage: mkcd DIRECTORY\n' >&2
    return 2
  }
  mkdir -p -- "$1" && cd -- "$1"
}

croot() {
  local root
  root=$(git rev-parse --show-toplevel 2>/dev/null) || return
  cd -- "$root"
}