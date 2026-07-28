# Interactive Bash configuration.
case $- in
  *i*) ;;
  *) return ;;
esac

if [[ ${DOTFILES_BASHRC_LOADED:-0} == 1 ]]; then
  return
fi
DOTFILES_BASHRC_LOADED=1

HISTCONTROL=ignoreboth:erasedups
HISTSIZE=50000
HISTFILESIZE=100000
HISTTIMEFORMAT='%Y-%m-%d %H:%M  '

shopt -s checkwinsize cmdhist histappend lithist

case ";${PROMPT_COMMAND:-};" in
  *';history -a;'*) ;;
  *) PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}" ;;
esac

path_prepend() {
  [[ -d "$1" ]] || return
  case ":$PATH:" in
    *":$1:"*) ;;
    *) PATH="$1:$PATH" ;;
  esac
}

path_prepend "$HOME/bin"
path_prepend "$HOME/.local/bin"
export PATH
unset -f path_prepend

if [[ -r /usr/share/bash-completion/bash_completion ]]; then
  source /usr/share/bash-completion/bash_completion
elif [[ -r /etc/bash_completion ]]; then
  source /etc/bash_completion
elif [[ -r /opt/homebrew/etc/profile.d/bash_completion.sh ]]; then
  source /opt/homebrew/etc/profile.d/bash_completion.sh
fi

for dotfile in constants.sh .bash_aliases .bash_prompt .bashrc.local; do
  if [[ -r "$HOME/$dotfile" ]]; then
    source "$HOME/$dotfile"
  fi
done
unset dotfile