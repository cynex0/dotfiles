#!/bin/bash
set -euo pipefail

case "${1:-}" in
  -h|--help) printf '%s\n' 'Usage: bash setup.sh [--configs-only]'; exit 0 ;;
  ''|--configs-only) ;;
  *) printf 'Unknown option: %s\n' "$1" >&2; exit 2 ;;
esac

root=$(cd "$(dirname "$0")" && pwd)
configs_only=${1:-}

if [[ "$configs_only" != --configs-only ]]; then
  if [[ $(uname -s) != Darwin ]]; then
    printf '%s\n' 'This installer is for macOS. On Linux, use stow common linux.' >&2
    exit 1
  fi
  if ! command -v brew >/dev/null 2>&1; then
    for brew_path in /opt/homebrew/bin/brew /usr/local/bin/brew; do
      if [[ -x "$brew_path" ]]; then
        eval "$("$brew_path" shellenv)"
        break
      fi
    done
  fi
  command -v brew >/dev/null 2>&1 || { printf '%s\n' 'Install Homebrew from https://brew.sh first.' >&2; exit 1; }
  brew bundle --file="$root/Brewfile"
fi

command -v stow >/dev/null 2>&1 || { printf '%s\n' 'Install GNU Stow first.' >&2; exit 1; }
stow --dir="$root" --target="$HOME" --no-folding common macos

if [[ "$configs_only" != --configs-only ]]; then
  clone_if_missing() {
    if [[ ! -d "$2" ]]; then
      git clone --depth 1 "$1" "$2"
    fi
  }
  zsh_dir="$HOME/.oh-my-zsh"
  clone_if_missing https://github.com/ohmyzsh/ohmyzsh.git "$zsh_dir"
  plugins="${ZSH_CUSTOM:-$zsh_dir/custom}/plugins"
  mkdir -p "$plugins"
  clone_if_missing https://github.com/zdharma-continuum/fast-syntax-highlighting.git "$plugins/fast-syntax-highlighting"
  clone_if_missing https://github.com/zsh-users/zsh-autosuggestions.git "$plugins/zsh-autosuggestions"
  clone_if_missing https://github.com/marlonrichert/zsh-autocomplete.git "$plugins/zsh-autocomplete"

  fnm install 22
  fnm install 24
  fnm default 22
  defaults write com.apple.dock autohide -bool true
  defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true

  printf '%s\n' 'Grant AeroSpace and Karabiner permissions in System Settings.' \
    'Set up Raycast and UnnaturalScrollWheels as needed, and install CommitMono Nerd Font if desired.'
fi

printf '%s\n' 'Dotfiles linked. Open a new login shell to load them.'
