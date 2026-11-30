# Load the standalone uv installer's PATH setup.
[[ -r "$HOME/.local/bin/env" ]] && . "$HOME/.local/bin/env"

# Use the existing history file and share new commands across tabs.
HISTFILE=${HISTFILE:-$HOME/.zsh_history}
HISTSIZE=100000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_FIND_NO_DUPS HIST_IGNORE_SPACE HIST_VERIFY

# Use the same Emacs-style editing keys as Oh My Zsh.
bindkey -e

# Tab offers a selection menu. Prefer exact case, then try either case.
autoload -Uz compinit
compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors 'di=01;36'

# Up/Down match the typed prefix. Bind both common arrow-key sequences.
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search

# Bold cyan directories in ls. BSD and GNU ls use different color settings.
case $OSTYPE in
  darwin*)
    export LSCOLORS='Gxfxcxdxbxegedabagacad'
    alias ls='/bin/ls -G'
    ;;
  linux*)
    alias ls='LS_COLORS="${LS_COLORS:+$LS_COLORS:}di=01;36" ls --color=auto'
    ;;
esac

# Git prompt. A plus marks staged changes and an asterisk marks unstaged
# edits to tracked files. Use git status -sb to see untracked files too.
autoload -Uz vcs_info add-zsh-hook
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:*' max-exports 3
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' stagedstr ' +'
zstyle ':vcs_info:git:*' unstagedstr ' *'
zstyle ':vcs_info:git:*' formats '%b' '%c' '%u'
zstyle ':vcs_info:git:*' actionformats '%b|%a' '%c' '%u'

# Pass branch and status to the prompt as literal text in %1v, %2v, and %3v.
update_git_prompt() {
  vcs_info
  psvar[1]=$vcs_info_msg_0_
  psvar[2]=$vcs_info_msg_1_
  psvar[3]=$vcs_info_msg_2_
}
add-zsh-hook precmd update_git_prompt

# Green/red arrow for the last command, bold cyan directory, optional Git info.
PROMPT='%B%(?.%F{green}.%F{red})➜%f  %F{cyan}%1~%f%b'
PROMPT+='%(1V. %F{blue}git:(%F{red}%1v%F{blue}%)%f.)'
PROMPT+='%F{green}%2v%f%F{red}%3v%f '
