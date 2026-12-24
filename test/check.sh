#!/usr/bin/env bash
# Check that an installed setup works. Run after ./install, on macOS or Ubuntu.
set -uo pipefail

failed=0
check() {
  if [[ $2 == "$3" ]]; then
    echo "ok    $1"
  else
    echo "FAIL  $1: expected '$2', got '$3'"
    failed=1
  fi
}

# Run a command in a fresh interactive login shell, with nothing inherited
fresh() {
  env -i HOME="$HOME" USER="$(id -un)" TERM=xterm-256color \
    PATH=/usr/bin:/bin:/usr/sbin:/sbin zsh -lic "$1" </dev/null
}

# fzf complains about zle only because there is no terminal here
check "shell starts without errors" "" \
  "$(fresh true 2>&1 | grep -v "can't change option: zle")"

for tool in delta direnv fd ffmpeg fzf gh git git-lfs go jq mise ncdu node npm pnpm rg sponge tldr tmux tree vim watch wget yarn; do
  check "$tool is installed" yes "$(fresh "whence -p $tool >/dev/null && echo yes" 2>/dev/null)"
done
check "gco is loaded" "gco: function" "$(fresh 'whence -w gco' 2>/dev/null)"
check "ctrl-r uses fzf" '"^R" fzf-history-widget' "$(fresh 'bindkey "^R"' 2>/dev/null)"

check "branch names generate" yes \
  "$([[ $(fresh branch-name-generator 2>/dev/null) =~ ^[a-z0-9_-]+-used-[a-z0-9-]+$ ]] && echo yes)"

# These are linked on macOS only
case $(uname) in Darwin) expected=yes ;; *) expected=no ;; esac
check "macOS git settings linked" "$expected" "$([[ -e ~/.gitconfig.os ]] && echo yes || echo no)"
check "Rex config linked" "$expected" "$([[ -e ~/.config/rex/init.lua ]] && echo yes || echo no)"

repo=$(mktemp -d)
check "global gitignore applies" ".DS_Store" "$(
  cd "$repo" && git init -q 2>&1 && touch .DS_Store && git check-ignore .DS_Store
)"
rm -rf "$repo"

repo=$(mktemp -d)
check "git commits, with lfs" "one" "$(
  cd "$repo" && git init -q 2>&1 && echo '*.bin filter=lfs' >.gitattributes && echo x >x.bin &&
    git add . 2>&1 && git commit -qm one 2>&1 && git log --format=%s
)"
rm -rf "$repo"

# scm_breeze: numbered git status, whose numbers then work as arguments
repo=$(mktemp -d)
check "scm_breeze numbers files" "[1] a.txt" "$(
  fresh "cd '$repo' && command git init -q && touch a.txt && gs >/dev/null; echo \"[1] \${e1:t}\"" 2>/dev/null
)"
check "scm_breeze expands numbers" "A  a.txt" "$(
  fresh "cd '$repo' && gs >/dev/null; ga 1 >/dev/null; command git status --short" 2>/dev/null
)"
rm -rf "$repo"

# A separate tmux server, so that a running one is left alone
unset TMUX
TMUX_TMPDIR=$(mktemp -d)
export TMUX_TMPDIR
export PATH="$PATH:/opt/homebrew/bin"
tmux new-session -d
for _ in {1..20}; do
  copy=$(tmux list-keys -T copy-mode-vi y)
  [[ $copy == *utils/clip* && -n $(tmux list-keys -T prefix Y 2>/dev/null) ]] && break
  sleep 0.5
done
check "tmux copies with clip" yes "$([[ $copy == *"$HOME/.local/bin/utils/clip"* ]] && echo yes || echo "$copy")"
check "tmux plugins loaded" yes "$([[ $(tmux list-keys -T prefix Y 2>/dev/null) == *tmux-yank* ]] && echo yes)"
tmux kill-server
rm -rf "$TMUX_TMPDIR"

exit $failed
