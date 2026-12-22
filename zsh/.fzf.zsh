# Completion and key bindings (Ctrl-R, Ctrl-T, Alt-C), wherever fzf is installed.
if [[ -o interactive ]] && command -v fzf &> /dev/null; then
  source <(fzf --zsh)
fi
