# user-local binaries (pip, cargo, etc.)
export PATH="$HOME/.local/bin:$PATH"

# large shared history, timestamps, no duplicates
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt EXTENDED_HISTORY SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_SAVE_NO_DUPS HIST_FIND_NO_DUPS HIST_IGNORE_SPACE

# emacs-style keybindings
bindkey -e
# up/down arrows search history for the current prefix
bindkey "^[[A" history-search-backward
bindkey "^[[B" history-search-forward

# colored completion
autoload -Uz compinit && compinit -C
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# colored output for common tools
alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias diff='diff --color=auto'

# git status in the prompt
ZSH_THEME_GIT_PROMPT_CLEAN="%B%F{green}✓%f%b"
source /usr/share/zsh/scripts/git-prompt.zsh
setopt PROMPT_SUBST

# git segment without gitprompt's trailing space + reset code
_gp() {
  local o r=$' %{\e[00m%}'
  o=$(gitprompt)
  print -rn -- "${o%"$r"}"
}

# display time taken by the previous command on current prompt
zmodload zsh/datetime
autoload -Uz add-zsh-hook
_took=''
_t_start() { _t0=$EPOCHREALTIME }
_t_end() {
  _took=''
  [[ -n $_t0 ]] || return
  local -i s=$(( EPOCHREALTIME - _t0 ))
  unset _t0
  (( s >= 1 )) || return
  if (( s >= 60 )); then
    _took=" %F{8}$(( s / 60 ))m$(( s % 60 ))s%f"
  else
    _took=" %F{8}${s}s%f"
  fi
}
add-zsh-hook preexec _t_start
add-zsh-hook precmd _t_end

# display prompt with git segment and time taken
_live=$'%/$(_gp)${_took}\n%(!.#.$) '
PROMPT=$_live

_stamp() {
  # temporarily show a timestamped prompt
  PROMPT='%F{8}%D{%F %T}%f %/ %(!.#.$) '
  # redraw the current line so the timestamp only lands in the scrollback
  zle reset-prompt
  # restore the plain prompt for the next line
  PROMPT=$_live
  # run the original accept-line
  zle .accept-line
}
# hook the builtin accept-line so executed commands get timestamped
zle -N accept-line _stamp

# rewrite the executed command to be single-line
h() { fc -ln -"${1:-10}" | sed 's/^[[:space:]]*//' | paste -sd ';' -; }

# history suggestions during typing
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
# syntax-highlight the current line
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
