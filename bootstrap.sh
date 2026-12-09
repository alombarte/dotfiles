#!/bin/bash
# New machine setup. The only requirement is a 1Password account.
#
#   curl -fsSL https://raw.githubusercontent.com/alombarte/dotfiles/master/bootstrap.sh | bash
#
set -euo pipefail

DOTFILES="$HOME/.dotfiles"

if [ "$(uname)" != "Linux" ] || ! command -v apt-get >/dev/null; then
  echo "This bootstrap supports Ubuntu/Debian only (for now)"; exit 1
fi

sudo apt-get update
sudo apt-get install -y git make stow curl gpg

# 1. 1Password app + CLI from 1Password's apt repository
if ! command -v op >/dev/null; then
  curl -sS https://downloads.1password.com/linux/keys/1password.asc \
    | sudo gpg --dearmor --yes --output /usr/share/keyrings/1password-archive-keyring.gpg
  echo "deb [arch=amd64 signed-by=/usr/share/keyrings/1password-archive-keyring.gpg] https://downloads.1password.com/linux/debian/amd64 stable main" \
    | sudo tee /etc/apt/sources.list.d/1password.list >/dev/null
  sudo mkdir -p /etc/debsig/policies/AC2D62742012EA22/ /usr/share/debsig/keyrings/AC2D62742012EA22
  curl -sS https://downloads.1password.com/linux/debian/debsig/1password.pol \
    | sudo tee /etc/debsig/policies/AC2D62742012EA22/1password.pol >/dev/null
  curl -sS https://downloads.1password.com/linux/keys/1password.asc \
    | sudo gpg --dearmor --yes --output /usr/share/debsig/keyrings/AC2D62742012EA22/debsig.gpg
  sudo apt-get update
  sudo apt-get install -y 1password 1password-cli
fi

# 2. Human step: sign in and enable the integrations
if [ ! -S "$HOME/.1password/agent.sock" ] || ! op whoami >/dev/null 2>&1; then
  cat <<'EOF'

==> Open 1Password, sign in, then go to Settings → Developer and enable:
      - Use the SSH agent
      - Integrate with 1Password CLI
EOF
  (nohup 1password >/dev/null 2>&1 &)
  read -rp "Press Enter when done... " </dev/tty
  op whoami >/dev/null 2>&1 || op signin >/dev/null
fi
export SSH_AUTH_SOCK="$HOME/.1password/agent.sock"

# 3. The repo (public, so https works before any key exists)
if [ ! -d "$DOTFILES" ]; then
  git clone https://github.com/alombarte/dotfiles.git "$DOTFILES"
fi
git -C "$DOTFILES" remote set-url origin git@github.com:alombarte/dotfiles.git

# 4. Software, dotfiles and private files
cd "$DOTFILES"
make all

echo
echo "Done. Log out and back in (docker group, default shell)."
