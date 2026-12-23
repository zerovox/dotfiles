#!/usr/bin/env bash
# Install what's missing from packages.txt, plus gco, on Ubuntu. Run by ./install.
# Upgrades nothing, and only uses sudo when there is something to install.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

installed() { [[ $(dpkg-query -W -f='${db:Status-Status}' "$1" 2>/dev/null) == installed ]]; }

apt_get() {
  local sudo=()
  (( EUID == 0 )) || sudo=(sudo)
  "${sudo[@]}" env DEBIAN_FRONTEND=noninteractive apt-get "$@"
}

missing=()
while read -r pkg; do
  [[ -z $pkg || $pkg == \#* ]] || installed "$pkg" || missing+=("$pkg")
done <packages.txt

# On a Wayland desktop, .bin/clip needs wl-copy. Look for installed sessions, not
# just the current one, so that this also works over ssh.
if [[ -n ${WAYLAND_DISPLAY:-} ]] || compgen -G '/usr/share/wayland-sessions/*.desktop' >/dev/null; then
  installed wl-clipboard || missing+=(wl-clipboard)
fi

if (( ${#missing[@]} )); then
  echo "Installing: ${missing[*]}"
  apt_get update -qq
  apt_get install -y -qq --no-upgrade "${missing[@]}"
fi

# Ubuntu names fd's command fdfind, as another package already had fd
if [[ ! -e ~/.local/bin/fd ]] && command -v fdfind >/dev/null; then
  mkdir -p ~/.local/bin
  ln -s "$(command -v fdfind)" ~/.local/bin/fd
fi

# gco isn't in Ubuntu's repositories, but each release has a .deb
if ! installed gco; then
  echo "Installing: gco"
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  chmod 755 "$tmp" # so that apt's own user can read the file
  curl -fsSL -o "$tmp/gco.deb" \
    "https://github.com/zerovox/gco/releases/latest/download/gco_linux_$(dpkg --print-architecture).deb"
  apt_get install -y -qq "$tmp/gco.deb"
fi

if [[ $(getent passwd "$(id -un)" | cut -d: -f7) != */zsh ]]; then
  echo "To make zsh your login shell: chsh -s $(command -v zsh)"
fi
