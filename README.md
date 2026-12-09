```
██████╗  ██████╗ ████████╗███████╗██╗██╗     ███████╗███████╗
██╔══██╗██╔═══██╗╚══██╔══╝██╔════╝██║██║     ██╔════╝██╔════╝
██║  ██║██║   ██║   ██║   █████╗  ██║██║     █████╗  ███████╗
██║  ██║██║   ██║   ██║   ██╔══╝  ██║██║     ██╔══╝  ╚════██║
██████╔╝╚██████╔╝   ██║   ██║     ██║███████╗███████╗███████║
╚═════╝  ╚═════╝    ╚═╝   ╚═╝     ╚═╝╚══════╝╚══════╝╚══════╝
```

My collection of **dotfiles, software and scripts**. On a new machine the only thing I need is my 1Password account.

# New machine (Ubuntu)

    curl -fsSL https://raw.githubusercontent.com/alombarte/dotfiles/master/bootstrap.sh | bash

It installs 1Password, waits for you to sign in and enable **Settings → Developer → SSH agent** and **Integrate with 1Password CLI**, clones this repo under `~/.dotfiles` and runs `make all`.

# Make targets

    make packages   # software from the .txt lists and packages/
    make dotfiles   # symlinks with stow: editors git term ssh
    make secrets    # private files from 1Password
    make test       # shellcheck

## Software
Declared in `.txt` files, comments and empty lines allowed:

- `linux-apt.txt` - installed with `apt-get`
- `linux-apt-uninstall.txt` - distro defaults that get REMOVED
- `linux-snap.txt` - installed with `snap` (flags such as `--classic` allowed)
- `mac-brew.txt` - Mac only, not maintained right now

Scripts under `packages/common` run everywhere, `packages/Linux` and `packages/Darwin` per OS.

## Secrets
This repo is public. Anything private lives in 1Password as documents named `dotfiles/<name>`, see `secrets.sh` for the list and paths.

    ./secrets.sh pull   # 1Password -> machine
    ./secrets.sh push   # machine -> 1Password, after editing one of those files

SSH keys never touch the disk: the 1Password SSH agent serves them and signs git commits. The repo only holds the public key. Old and customer keys are archived in Dropbox (`~/Dropbox/DOTFILES/.ssh`), use them with `ssh -i`.
