#!/bin/bash
# Google Chrome (adds its own apt repository for updates)
set -e

if ! command -v google-chrome &>/dev/null; then
    tmp=$(mktemp -d)
    curl -fsSL https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb -o "$tmp/chrome.deb"
    sudo apt-get install -y "$tmp/chrome.deb"
    rm -rf "$tmp"
fi
