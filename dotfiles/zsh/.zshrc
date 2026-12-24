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
source /usr/share/zsh/scripts/git-prompt.zsh
setopt PROMPT_SUBST

# show a timestamp before each executed command post-execution
_live=$'%/$(gitprompt)\n%(!.#.$) '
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
# hook the builtin accept-line executed commands get timestamped
zle -N accept-line _stamp

# rewrite the executed command to be single-line
h() { fc -ln -"${1:-10}" | sed 's/^[[:space:]]*//' | paste -sd ';' -; }

# history suggestions during typing
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
# syntax-highlight the current line
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
