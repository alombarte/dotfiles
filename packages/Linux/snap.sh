#!/bin/bash
# Installs all the snap packages declared in linux-snap.txt

dir=$(dirname "$(realpath "$0")")

# The TXT files can contain comments using # or empty lines
grep -v '^\s*$\|^\s*#' "$dir/../../linux-snap.txt" | while read -r -a pkg; do
    sudo snap install "${pkg[@]}"
done
