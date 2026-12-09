#!/bin/bash
# Installs all the software packages from the txt file and removes
# other default packages in the distro.

dir=$(dirname "$(realpath "$0")")

# The TXT files can contain comments using # or empty lines
read -r -a to_install <<< "$(grep -v '^\s*$\|^\s*#' "$dir/../../linux-apt.txt" | tr '\n' ' ')"
read -r -a to_remove <<< "$(grep -v '^\s*$\|^\s*#' "$dir/../../linux-apt-uninstall.txt" | tr '\n' ' ')"

sudo apt-get update
sudo apt-get install -y "${to_install[@]}"
# One by one: a package missing in this release must not abort the rest
for pkg in "${to_remove[@]}"; do
    dpkg -s "$pkg" &>/dev/null && sudo apt-get remove -y "$pkg"
done
sudo apt-get autoremove -y
