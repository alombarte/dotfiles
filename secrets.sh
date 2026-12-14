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
)

# Whole folders: every file inside goes as "dotfiles/<prefix>/<file>"
# prefix | local dir
DIRS=(
  "tif|$HOME/.config/tif"
)

command -v op >/dev/null || { echo "Install the 1Password CLI first (op)"; exit 1; }

# Add to FILES the files of each folder in DIRS: the local ones (push)
# or the ones already in 1Password (pull)
add_dir_files() {
  for entry in "${DIRS[@]}"; do
    prefix="${entry%%|*}"; dir="${entry#*|}"
    if [ "$1" = local ]; then
      [ -d "$dir" ] || continue
      while read -r f; do
        FILES+=("$prefix/$(basename "$f")|$f")
      done < <(find "$dir" -maxdepth 1 -type f | sort)
    else
      while read -r title; do
        FILES+=("${title#dotfiles/}|$dir/${title#dotfiles/"$prefix"/}")
      done < <(op document list --format json | python3 -c '
import json, sys
for d in json.load(sys.stdin):
    if d["title"].startswith(sys.argv[1]): print(d["title"])
' "dotfiles/$prefix/")
    fi
  done
}

pull() {
  add_dir_files remote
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
  add_dir_files local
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
