# dotfiles

[![Install](https://github.com/zerovox/dotfiles/actions/workflows/install.yml/badge.svg)](https://github.com/zerovox/dotfiles/actions/workflows/install.yml)

Shell, git, tmux and tool setup for macOS and Ubuntu.

## Install

Clone to the path [gco](https://github.com/zerovox/gco) would use, so that it can find this repo too.

**macOS**, after installing [Homebrew](https://brew.sh). Repos live on a volume mounted at `/Volumes/git`:

```sh
git clone https://github.com/zerovox/dotfiles.git /Volumes/git/github.com/zerovox/dotfiles
cd /Volumes/git/github.com/zerovox/dotfiles
./install
```

**Ubuntu** 24.04 or 26.04:

```sh
sudo apt install git python3 curl
git clone https://github.com/zerovox/dotfiles.git ~/src/github.com/zerovox/dotfiles
cd ~/src/github.com/zerovox/dotfiles
./install
chsh -s /usr/bin/zsh
```

Then open a new terminal. `./install` is safe to run again: it links config, adds missing packages and doesn't upgrade ones you have. `./install --dry-run` shows what it would do.

## What's here

| Path | What it is |
| --- | --- |
| `install.conf.yaml` | Everything `./install` does, run by [dotbot](https://github.com/anishathalye/dotbot) |
| `brew/Brewfile` | macOS packages and apps |
| `apt/` | Ubuntu packages, plus `gco` from its latest release. `desktop.txt` and `snaps.txt` are only for machines with a Wayland desktop |
| `mise/global.toml` | Default Node, pnpm and Yarn versions, managed by [mise](https://mise.jdx.dev) |
| `zsh/` | zsh, using [Prezto](https://github.com/sorin-ionescu/prezto) |
| `scm_breeze/`, `scm_breeze_config/` | [SCM Breeze](https://github.com/scmbreeze/scm_breeze): git aliases and numbered `git status` |
| `git/` | git config |
| `tmux/` | tmux config. `hint` shows the key bindings |
| `iterm2/`, `rectangle/`, `rex/` | macOS app settings |
| `umbriel/`, `noctalia/` | Linux desktop: [Umbriel](https://docs.noctalia.dev/umbriel/) compositor and [Noctalia](https://docs.noctalia.dev) shell |
| `.bin/` | Scripts, on the `PATH` |
| `test/` | Tests for the install |

## Making changes

**Packages:** add tools to both `brew/Brewfile` and `apt/packages.txt`, and Linux desktop apps to `apt/desktop.txt` or `apt/snaps.txt`. `dotfiles-drift` lists what a machine has that isn't tracked here, and the reverse. To hide one machine's own packages, list them in `~/.dotfiles-drift-ignore`, which isn't tracked.

**Node:** a project's `.nvmrc` or `.node-version` wins over the default in `mise/global.toml`.

**Machine-specific shell config:** put it in `~/.zshrc-local`, or `~/.zlogin-local` for things to show once at login. Neither is tracked.

**iTerm2:** it loads its settings from `iterm2/` and may offer to save changes there. Check the diff before committing, as this repo is public.

**Rectangle:** its settings are only copied to a Mac that has none. To save new ones, copy `~/Library/Preferences/com.knollsoft.Rectangle.plist` to `rectangle/`.

**Rex:** key bindings are in `rex/init.lua`. Run `rex config reload` after editing it. Theme and layout are in `rex/setup.sh`, which only sets ones a Mac doesn't have, so add new choices there by hand.

**Noctalia:** changes made in its settings window go to `~/.local/state/noctalia/settings.toml`, which overrides `noctalia/noctalia.toml`. Copy ones worth sharing into the tracked file by hand. Put the location and wallpaper folder in `~/.config/noctalia/zz-local.toml`, which isn't tracked:

```toml
[location]
address = "City, Region"

[wallpaper]
directory = "/home/me/Pictures/Wallpapers"
```

Noctalia and Umbriel need Ubuntu 26.04 or later. `./install` skips them on older versions.

### git config

Later files override earlier ones:

| File | For | Tracked |
| --- | --- | --- |
| `~/.gitconfig` | Everywhere | `git/.gitconfig` |
| `~/.gitconfig.os` | macOS only | `git/darwin.gitconfig` |
| `~/.gitconfig.local` | One machine, such as `gco.root` or a credential helper on Ubuntu | No |
| `~/.gitconfig.hosts` | One git host, such as a work email | No, generated |

`git host-config` generates the last one from the repos you have checked out. Repos from a host then also use `<gco root>/<host>/.gitconfig`, if you create it. `./install` runs this too, but run it again after cloning from a new host.

**Global gitignore:** `./install` generates `~/.gitignore` from `git/.gitignore` and then `~/.gitignore.local`, which isn't tracked. Put one machine's ignores in the local file, and run `./install` again after editing either.

## Updating

```sh
git submodule update --remote dotbot scm_breeze
git add dotbot scm_breeze  # first, as ./install resets them to the recorded versions
./install                  # also updates Prezto
brew upgrade               # or: sudo apt update && sudo apt upgrade
mise upgrade
```

Run the tests before committing.

In tmux, `ctrl-a` then `U` updates plugins. On Ubuntu, `gco` doesn't update itself: run `sudo apt remove gco`, then `./install`.

After updating SCM Breeze, compare its `*.example` files with `scm_breeze_config/` for new settings.

## Testing

```sh
test/check.sh          # check this machine
test/ubuntu.sh 24.04   # full install on a clean Ubuntu, needs Docker
```

GitHub Actions runs the full install on macOS and both Ubuntu versions for every push to `main`, every pull request, and weekly. Dependabot opens pull requests to update the submodules and actions.
