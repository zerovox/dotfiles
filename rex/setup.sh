#!/usr/bin/env bash
# Seed the Rex app settings that init.lua can't hold yet. Ones already set are kept.
# Rex stores these with private state, such as recent activity, so list them here
# rather than copying its plist.
set -euo pipefail
domain=com.superlogical.rex

seed() {
  defaults read "$domain" "$1" >/dev/null 2>&1 || defaults write "$domain" "$@"
}

seed Workspace.darkThemeID -string merino-dark
seed Workspace.lightThemeID -string merino-light
seed Workspace.interfaceStyle -string useTheme
seed Workspace.tabStyle -string vertical
seed Workspace.sidebarPosition -string left
seed Workspace.tabBarEdge -string bottom
seed Workspace.tabIconTintMode -string off
seed rex.agents.names-sessions -bool false
