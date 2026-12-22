#!/usr/bin/env bash
# Test ./install on a clean Ubuntu in Docker: test/ubuntu.sh 24.04
set -euo pipefail
version=${1:?usage: test/ubuntu.sh <ubuntu version>}
src=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
image=dotfiles-test:$version

# Docker images leave out /usr/share/doc, where Ubuntu puts fzf's key bindings
docker build -q -t "$image" - <<EOF
FROM ubuntu:$version
RUN rm -f /etc/dpkg/dpkg.cfg.d/excludes \
  && apt-get update -qq \
  && apt-get install -y -qq git python3 curl sudo ca-certificates >/dev/null 2>&1 \
  && useradd -m tester \
  && echo 'tester ALL=(ALL) NOPASSWD:ALL' >/etc/sudoers.d/tester
USER tester
WORKDIR /home/tester
EOF

# GITHUB_TOKEN, if set, avoids GitHub's rate limit when mise looks up versions
docker run --rm -i -e GITHUB_TOKEN -v "$src:/src:ro" "$image" bash -s <<'EOF'
set -euo pipefail
repo=~/src/github.com/zerovox/dotfiles
mkdir -p "$(dirname "$repo")"
cp -r /src "$repo"
cd "$repo"

# Keep stdin away from the commands below: it is this script
./install </dev/null
test/check.sh </dev/null

echo "== Again, now with a Wayland desktop"
if command -v wl-copy; then echo "FAIL  wl-clipboard installed without Wayland"; exit 1; fi
sudo mkdir -p /usr/share/wayland-sessions
sudo touch /usr/share/wayland-sessions/ubuntu.desktop
tmux -f /dev/null new-session -d # as if started before the config was installed
./install </dev/null >/tmp/again.log 2>&1 || { cat /tmp/again.log; exit 1; }
command -v wl-copy >/dev/null || { echo "FAIL  wl-clipboard not installed"; exit 1; }
echo "ok    second install adds: $(sed -n 's/^Installing: //p' /tmp/again.log)"
EOF
