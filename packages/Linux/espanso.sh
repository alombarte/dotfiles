#!/bin/bash
# Espanso text expander. The snap is X11-only, so use the release .deb for the session type.
set -e

if ! command -v espanso &>/dev/null; then
    flavour=x11
    [ "$XDG_SESSION_TYPE" = "wayland" ] && flavour=wayland
    tmp=$(mktemp -d)
    curl -fsSL "https://github.com/espanso/espanso/releases/latest/download/espanso-debian-$flavour-amd64.deb" -o "$tmp/espanso.deb"
    sudo apt-get install -y "$tmp/espanso.deb"
    rm -rf "$tmp"
    # Wayland needs this capability to inject keys
    [ "$flavour" = "wayland" ] && sudo setcap "cap_dac_override+p" "$(which espanso)"
    espanso service register && espanso start
fi
