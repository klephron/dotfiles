#!/usr/bin/env bash

set -euo pipefail

root=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
profile=${1:-linux-cli}

cd "$root"

source "profiles/$profile/.xdgenv"

if ! command -v make >/dev/null 2>&1; then
  echo "Error: make is not installed." >&2
  exit 1
fi

make "install/$profile"

# Prepend $source_cmd to $profile_file if missing.
if [[ -L "$HOME/.pprofile" ]]; then
  profile_file="$HOME/.profile"
  source_cmd='. "$HOME/.pprofile"'

  if [[ ! -s "$profile_file" ]]; then
    printf '%s\n' "$source_cmd" > "$profile_file"
  elif ! grep -Fxq "$source_cmd" "$profile_file"; then
    sed -i "1i$source_cmd" "$profile_file"
  fi
fi

if command -v xdg-user-dirs-update >/dev/null 2>&1; then
  ./scripts/xdg-user-dirs-sync.sh
fi
