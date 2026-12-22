#!/usr/bin/env bash
# Point iTerm2 at the settings in this folder. Takes effect when iTerm2 next starts.
set -euo pipefail
dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
defaults write com.googlecode.iterm2 PrefsCustomFolder -string "$dir"
defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true
