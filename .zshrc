export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=50000
SAVEHIST=50000
mkdir -p -- "${HISTFILE:h}"

setopt append_history
setopt extended_history
setopt hist_ignore_all_dups
setopt hist_reduce_blanks
setopt interactive_comments
setopt share_history

typeset -U path PATH
path=("$HOME/.local/bin" "$HOME/bin" $path)
export PATH

autoload -Uz compinit vcs_info
mkdir -p -- "$XDG_CACHE_HOME/zsh"
compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"

bindkey -e
zstyle ':vcs_info:git:*' formats ' %%F{214}(%b)%%f'
precmd_functions+=(vcs_info)
setopt prompt_subst
PROMPT='%F{39}%n@%m%f %F{70}%~%f${vcs_info_msg_0_}\n%# '
RPROMPT='%(?..%F{196}%?%f)'

for dotfile in constants.sh .bash_aliases .zshrc.local; do
  if [[ -r "$HOME/$dotfile" ]]; then
    source "$HOME/$dotfile"
  fi
done
unset dotfile