#!/usr/bin/env bash
# Install what's missing from packages.txt, plus gco, on Ubuntu. Run by ./install.
# On a Wayland desktop, also install desktop.txt and snaps.txt.
# Upgrades nothing, and only uses sudo when there is something to install.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

installed() { [[ $(dpkg-query -W -f='${db:Status-Status}' "$1" 2>/dev/null) == installed ]]; }

as_root() {
  if (( EUID == 0 )); then "$@"; else sudo "$@"; fi
}

apt_get() { as_root env DEBIAN_FRONTEND=noninteractive apt-get "$@"; }

# Print the packages listed in a file that aren't installed
missing_from() {
  local pkg
  while read -r pkg; do
    [[ -z $pkg || $pkg == \#* ]] || installed "$pkg" || echo "$pkg"
  done <"$1"
}

install_packages() {
  (( $# )) || return 0
  echo "Installing: $*"
  apt_get update -qq
  apt_get install -y -qq --no-upgrade "$@"
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
chmod 755 "$tmp" # so that apt's own user can read files in it

# Download a file to a path only root can write to
fetch_as_root() {
  curl -fsSL -o "$tmp/download" "$1"
  as_root install -D -m 644 "$tmp/download" "$2"
}

# Set up the repository a desktop package comes from, if it isn't in Ubuntu's.
# Fails when there is none for this machine.
add_repository() {
  local sources=/etc/apt/sources.list.d arch codename
  arch=$(dpkg --print-architecture)
  codename=$(. /etc/os-release && echo "$VERSION_CODENAME")

  case $1 in
    1password)
      [[ $arch == amd64 ]] || return 1
      [[ ! -e $sources/1password.sources ]] || return 0
      # The package replaces this file with its own version, and its own key
      fetch_as_root https://downloads.1password.com/linux/keys/1password.asc \
        /usr/share/keyrings/1password-archive-keyring.asc
      as_root tee "$sources/1password.sources" >/dev/null <<'EOF'
Types: deb
URIs: https://downloads.1password.com/linux/debian/amd64
Suites: stable
Components: main
Architectures: amd64
Signed-By: /usr/share/keyrings/1password-archive-keyring.asc
EOF
      ;;
    mullvad-vpn)
      [[ ! -e $sources/mullvad.sources ]] || return 0
      fetch_as_root https://repository.mullvad.net/deb/mullvad-keyring.asc \
        /usr/share/keyrings/mullvad-keyring.asc
      as_root tee "$sources/mullvad.sources" >/dev/null <<'EOF'
Types: deb
URIs: https://repository.mullvad.net/deb/stable/
Suites: stable
Components: main
Signed-By: /usr/share/keyrings/mullvad-keyring.asc
EOF
      ;;
    noctalia | umbriel)
      # Needs Ubuntu 26.04 or later. Add new releases here once they are in
      # https://pkg.noctalia.dev/deb/
      [[ $codename == resolute || $codename == stonking ]] || return 1
      [[ ! -e $sources/noctalia-$codename.sources ]] || return 0
      # The signing key is a package, so that it can be updated
      curl -fsSL -o "$tmp/keyring.deb" https://pkg.noctalia.dev/deb/nickh-archive-keyring.deb
      apt_get install -y -qq "$tmp/keyring.deb"
      fetch_as_root "https://pkg.noctalia.dev/deb/noctalia-$codename.sources" \
        "$sources/noctalia-$codename.sources"
      ;;
  esac
}

mapfile -t missing < <(missing_from packages.txt)
install_packages "${missing[@]}"

# Look for installed Wayland sessions, not just the current one, so that this
# also works over ssh
if [[ -n ${WAYLAND_DISPLAY:-} ]] || compgen -G '/usr/share/wayland-sessions/*.desktop' >/dev/null; then
  mapfile -t missing < <(missing_from desktop.txt)
  available=()
  for pkg in "${missing[@]}"; do
    if add_repository "$pkg"; then
      available+=("$pkg")
    else
      echo "Skipping $pkg: not available for this Ubuntu version or processor"
    fi
  done
  install_packages "${available[@]}"

  # Snaps need a running systemd, which containers don't have
  if command -v snap >/dev/null && [[ -d /run/systemd/system ]]; then
    while read -r name options; do
      [[ -n $name && $name != \#* ]] || continue
      snap list "$name" >/dev/null 2>&1 && continue
      echo "Installing snap: $name"
      # Unquoted, as there may be no options
      as_root snap install "$name" $options </dev/null
    done <snaps.txt
  fi
fi

# Ubuntu names fd's command fdfind, as another package already had fd
if [[ ! -e ~/.local/bin/fd ]] && command -v fdfind >/dev/null; then
  mkdir -p ~/.local/bin
  ln -s "$(command -v fdfind)" ~/.local/bin/fd
fi

# gco isn't in Ubuntu's repositories, but each release has a .deb
if ! installed gco; then
  echo "Installing: gco"
  curl -fsSL -o "$tmp/gco.deb" \
    "https://github.com/zerovox/gco/releases/latest/download/gco_linux_$(dpkg --print-architecture).deb"
  apt_get install -y -qq "$tmp/gco.deb"
fi

if [[ $(getent passwd "$(id -un)" | cut -d: -f7) != */zsh ]]; then
  echo "To make zsh your login shell: chsh -s $(command -v zsh)"
fi
