#
# Defines environment variables.
#
# Authors:
#   Sorin Ionescu <sorin.ionescu@gmail.com>
#

# Ensure that a non-login, non-interactive shell has a defined environment.
if [[ ( "$SHLVL" -eq 1 && ! -o LOGIN ) && -s "${ZDOTDIR:-$HOME}/.zprofile" ]]; then
  source "${ZDOTDIR:-$HOME}/.zprofile"
fi

export GOPATH=$HOME/go
# export TSC_NONPOLLING_WATCHER=true
# export NODE_TLS_REJECT_UNAUTHORIZED="0"

if [[ -s "/usr/libexec/java_home" ]]; then
  # JAVA_HOME
  export JAVA_VERSION=17
  export JAVA_HOME=$(/usr/libexec/java_home)
fi

if [[ -s "$HOME/.cargo/env" ]]; then
  . "$HOME/.cargo/env"
fi
