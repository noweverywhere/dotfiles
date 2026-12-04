# some ls aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

alias maketags='ctags -R --exclude=.git --exclude=node_modules --exclude=test -f tags'

# docker related stuff
alias doco="docker-compose"

alias be="bundle exec"
alias brs="be rspec"

alias please="sudo !!"
alias tree="tree -I node_modules"
alias :e=vim

alias clean-branches="git branch --merged | egrep -v \"(^\*|master|dev)\" | xargs git branch -d"

alias current_branch="git rev-parse --abbrev-ref HEAD"

alias same_remote="git branch --set-upstream-to=origin/\$(current_branch) \$(current_branch)"

alias erb_lint="bundle exec erblint app/**/*.{html,js,text}{+*,}.erb --autocorrect"

if command -v pbcopy >/dev/null 2>&1; then
  alias cpwd="pwd | tr -d '\n' | pbcopy"
elif command -v xclip >/dev/null 2>&1; then
  alias cpwd="pwd | tr -d '\n' | xclip -selection clipboard"
elif command -v xsel >/dev/null 2>&1; then
  alias cpwd="pwd | tr -d '\n' | xsel --clipboard --input"
fi
