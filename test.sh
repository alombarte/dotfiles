#!/bin/bash
# Lint every shell script in the repo
shopt -s globstar
shellcheck -S warning ./*.sh packages/**/*.sh utils/*.sh term/*.sh && echo "Looking good!"
