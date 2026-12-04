#!/bin/bash

set -e

report="$HOME/Dotfiles/global_node_packages.txt"
tmp=$(mktemp "${report}.XXXXXX")
trap 'if [ -n "$tmp" ]; then rm -f -- "$tmp"; fi' EXIT

npm list -g --depth=0 > "$tmp"
mv -f -- "$tmp" "$report"
tmp=
cat "$report"
