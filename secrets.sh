#!/bin/bash
# Private files that cannot live in this public repo are kept in 1Password
# as documents titled "dotfiles/<name>".
#
#   ./secrets.sh pull   # 1Password -> this machine (new machine setup)
#   ./secrets.sh push   # this machine -> 1Password (after editing a file)
#
# Needs the 1Password app with "Integrate with 1Password CLI" enabled.
# Personal account by default; override with OP_ACCOUNT.
# Vault used for new documents: OP_VAULT (default "Private").
set -euo pipefail

DOTFILES="$(dirname "$(realpath "$0")")"
export OP_ACCOUNT="${OP_ACCOUNT:-my.1password.com}"

# document name | local path
FILES=(
  "aws-credentials|$HOME/.aws/credentials"
  "aws-config|$HOME/.aws/config"
  "rclone.conf|$HOME/.config/rclone/rclone.conf"
  "gitrepos|$HOME/.gitrepos"
  "rclone_excluded_files.txt|$HOME/.rclone_excluded_files.txt"
  "espanso-personal.yml|$DOTFILES/term/.config/espanso/match/personal.yml"
  "tif/data-path|$HOME/.config/tif/data-path"
  "tif/calendar-url|$HOME/.config/tif/calendar-url"
  "tif/calendar-hide|$HOME/.config/tif/calendar-hide"
  "tif/gmail-client.json|$HOME/.config/tif/gmail-client.json"
  "tif/gmail-token.json|$HOME/.config/tif/gmail-token.json"
)

command -v op >/dev/null || { echo "Install the 1Password CLI first (op)"; exit 1; }

pull() {
  for entry in "${FILES[@]}"; do
    name="${entry%%|*}"; path="${entry#*|}"
    mkdir -p "$(dirname "$path")"
    if op document get "dotfiles/$name" --out-file "$path" --force >/dev/null; then
      chmod 600 "$path"
      echo "✓ $path"
    else
      echo "✗ dotfiles/$name not found in 1Password"
    fi
  done
}

push() {
  vault="${OP_VAULT:-Private}"
  for entry in "${FILES[@]}"; do
    name="${entry%%|*}"; path="${entry#*|}"
    # -e follows symlinks
    [ -e "$path" ] || { echo "- skip $path (missing)"; continue; }
    if op document get "dotfiles/$name" --vault "$vault" >/dev/null 2>&1; then
      op document edit "dotfiles/$name" "$path" --vault "$vault" >/dev/null
      echo "↻ dotfiles/$name"
    else
      op document create "$path" --title "dotfiles/$name" --vault "$vault" --tags dotfiles >/dev/null
      echo "+ dotfiles/$name"
    fi
  done
}

case "${1:-}" in
  pull) pull ;;
  push) push ;;
  *) echo "Usage: $0 pull|push"; exit 1 ;;
esac
