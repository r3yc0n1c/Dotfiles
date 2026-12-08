# eza aliases

alias ls='eza --icons=auto'
alias ll='eza -l --icons=auto --git'
alias la='eza -la --icons=auto --git'
alias llt='eza --tree --level=2 --icons=auto'   # long lit tree
alias l='eza -l --icons=auto'
alias lg='eza -l --git --icons=auto'
alias ldot='eza -ld .* --icons=auto'
alias bat='batcat'
alias fd='fdfind'

# terminal and env
if [ -n "$ZSH_VERSION" ]; then
  alias envpull='source ~/.zshrc'
elif [ -n "$BASH_VERSION" ]; then
  alias envpull='source ~/.bashrc'
fi


# git
alias gco='git checkout'
alias gs='git status'
alias glo='git log --oneline'

alias py3=python3
alias tdev=~/Documents/scripts/tmux-dev.sh
alias uup='sudo apt-fast update && sudo apt-fast upgrade'
alias af='sudo apt-fast'
alias arem='sudo apt-fast autoremove'
