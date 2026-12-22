#
# Executes commands at the start of an interactive session.
#
# Authors:
#   Sorin Ionescu <sorin.ionescu@gmail.com>
#

# Source Prezto.
if [[ -s "${ZDOTDIR:-$HOME}/.zprezto/init.zsh" ]]; then
  source "${ZDOTDIR:-$HOME}/.zprezto/init.zsh"
fi

# Stop the prompt's background `git status` from taking .git/index.lock, which
# makes concurrent git commands fail in large repos.
if (( $+functions[prompt_sorin_async_git] )); then
  functions[prompt_sorin_async_git]="local -x GIT_OPTIONAL_LOCKS=0
${functions[prompt_sorin_async_git]}"
fi

# Customize to your needs...

HISTSIZE=100000
SAVEHIST=100000
REPORTTIME=10
# ALIASES
alias hlog='git log --date-order --all --graph --format="%C(green)%h %Creset%C(yellow)%an%Creset %C(blue bold)%ar%Creset %C(red bold)%d%Creset %s"'
alias olog='git log origin/`git rev-parse --abbrev-ref HEAD` --date-order --graph --format="%C(green)%h %Creset%C(yellow)%an%Creset %C(blue bold)%ar%Creset %C(red bold)%d%Creset %s"'

alias ag='rg'
alias y='yarn'
alias yb='yarn build'
alias yl='yarn lint'
alias yf='yarn lint --fix'
alias ts='ts "[%Y-%m-%d %H:%M:%.S]"'
alias gpu='git push -u origin $(git rev-parse --abbrev-ref HEAD)'
alias gcb='git checkout -b'
alias gcr='git checkout -b $(branch-name-generator)'
alias grr='git fetch && git add . && git stash && git checkout origin/develop && gcr && git stash pop'
alias gsr='git add . && git stash && git checkout origin/develop && gcr && git stash pop'
alias gsdc='git add . && git stash && git checkout origin/develop-cached && gcr && git stash pop && git add .'
alias gdl='git branch -D `git branch | grep -v \* | xargs`'
alias gcdd='git checkout develop'
alias gcd='git checkout origin/develop'
alias gcdc='git checkout origin/develop-cached'
alias ...="cd ../../"
alias ....="cd ../../../"
alias wgc='./node_modules/.bin/wizard generate changelog'
alias tls='tree -shL 1'
alias hint='less ~/.tmux-hints'
alias rsync='rsync --stats --progress'
# Open a dated note. Dates use zsh's strftime, as BSD and GNU `date` differ.
zmodload zsh/datetime
function _note { touch ~/Notes/$1.txt && idea ~/Notes/$1.txt }
function _days_ago { strftime %F $(( EPOCHSECONDS - $1 * 86400 )) }
function note { _note $(_days_ago 0) }
function ynote { _note $(_days_ago 1) }
function wnote {
  # The last Monday before today
  local days=$(( $(strftime %u $EPOCHSECONDS) - 1 ))
  _note weekly-$(_days_ago $(( days ? days : 7 )))
}
alias notes='idea ~/Notes/'
alias h='eval "$(history -1000 | cut -c 8- | fzf)"'

function gac {
  git diff --cached | llm 'Write a short plain text commit message for the following diff. It should have a single short message title, and additional bullets in the message body if relevant. Do not detail all technical changes, focus on the intention of the change. Removed TODOs may give hints to the indicate then intention of the changes. Return only the message, do not wrap the response in ticks. Avoid words like enhance and improve.' --no-stream > /tmp/gac.txt

  vi /tmp/gac.txt

  git commit -F /tmp/gac.txt

  rm -f /tmp/gac.txt
}

[ -s "$HOME/.scm_breeze/scm_breeze.sh" ] && source "$HOME/.scm_breeze/scm_breeze.sh"

function f {
  find -L . -name *$1* -print
}

function movtogif() {
  rm /tmp/palette.png
  ffmpeg -i "$1" -vf "fps=10,scale=-1:-1:flags=lanczos,palettegen" -y /tmp/palette.png
  ffmpeg -i "$1" -i /tmp/palette.png -lavfi "fps=10,scale=-1:-1:flags=lanczos [x]; [x][1:v] paletteuse" -y "${1%.*}.gif"
}

if [[ -s ~/.fzf.zsh ]]; then
    source ~/.fzf.zsh
    if command -v fzf &> /dev/null
    then
        # If we found fzf, rebind fasd alias to use fzf
        unalias j
        function j {
          cd $(fasd -l -R $1 | fzf)
        }
    fi
fi

# Git checkpoint stash with optional message
gcheck() {
    if [ $# -eq 0 ]; then
        # No message provided, create one from branch and timestamp
        local branch=$(git branch --show-current)
        local timestamp=$(date +"%Y-%m-%d_%H:%M:%S")
        local message="checkpoint: ${branch}_${timestamp}"
    else
        # Use provided message
        local message="checkpoint: $*"
    fi
    
    git stash push -m "$message"
    git stash apply "stash@{0}"
}

# List all checkpoint stashes
gcheckls() {
    git stash list | grep "checkpoint:"
}

# `open` is macOS only
if ! command -v open &> /dev/null; then
  function open { xdg-open "$@" &> /dev/null }
fi

# Print the web URL for a git remote (default: origin)
function _git_web_url () {
  emulate -L zsh
  local me=${funcstack[2]:-$0} remote=${1:-origin} url host slug

  if ! command git rev-parse --git-dir >/dev/null 2>&1; then
    print -u2 "$me: not inside a Git repository"
    return 1
  fi

  url=$(command git remote get-url "$remote" 2>/dev/null) || {
    print -u2 "$me: no remote named '$remote'"
    return 1
  }

  local scheme=https
  case $url in
    http://*|https://*)
      [[ $url == http://* ]] && scheme=http
      url=${url#*://}
      host=${${url%%/*}##*@}             # drop user[:token]@, keep :port
      slug=${url#*/}
      ;;
    ssh://*|git+ssh://*|git://*)
      url=${url#*://}
      host=${${${url%%/*}##*@}%%:*}      # drop user@ and ssh :port
      slug=${url#*/}
      ;;
    *://*)
      ;;                                 # file:// and other non-web schemes
    [^/]*:*)
      host=${${url%%:*}##*@}             # scp-like [user@]host:path
      slug=${url#*:}
      ;;
  esac

  slug=${${${slug#/}%/}%.git}
  if [[ -z $host || -z $slug || $host == */* ]]; then
    print -u2 "$me: can't make a web URL from '$remote' remote: $url"
    return 1
  fi

  print -r -- "$scheme://$host/$slug"
}

# Open a GitHub compare page for the current branch
function pr () {
  emulate -L zsh
  local url branch encoded= c

  url=$(_git_web_url) || return

  branch=$(command git symbolic-ref --quiet --short HEAD) || {
    print -u2 "pr: HEAD is detached; check out a branch first"
    return 1
  }

  if ! command git show-ref --verify --quiet "refs/remotes/origin/$branch"; then
    print -u2 "pr: '$branch' isn't on origin; push it first (gpu)"
    return 1
  fi

  # Percent-encode the branch name byte by byte, keeping '/'
  local LC_ALL=C
  for c in ${(s::)branch}; do
    [[ $c == [A-Za-z0-9/._~-] ]] && encoded+=$c || encoded+=$(printf '%%%02X' "'$c")
  done

  open "$url/compare/$encoded"
}

# Open the repository's web page
function repo () {
  emulate -L zsh
  local url
  url=$(_git_web_url) || return
  open "$url"
}

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# Source local additions
if command -v mise &> /dev/null; then
  eval "$(mise activate zsh)"
fi

if [[ -s ~/.zshrc-local ]]; then
  source ~/.zshrc-local
fi

# gco: clone and cd to git repositories. Keep this after scm_breeze, whose
# gco alias (git checkout) it replaces.
if command -v gco &> /dev/null; then
  eval "$(command gco init zsh)"
fi
