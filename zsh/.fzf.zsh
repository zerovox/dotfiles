# Completion and key bindings (Ctrl-R, Ctrl-T, Alt-C), wherever fzf is installed.
if [[ -o interactive ]] && command -v fzf &> /dev/null; then
  if fzf --zsh &> /dev/null; then
    source <(fzf --zsh)
  else
    # fzf before 0.48, as in Ubuntu 24.04, has these as files instead
    for file in /usr/share/doc/fzf/examples/{completion,key-bindings}.zsh; do
      [[ -r $file ]] && source $file
    done
    unset file
  fi
fi
