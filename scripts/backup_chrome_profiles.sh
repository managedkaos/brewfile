#!/bin/bash

set -e
shopt -s nullglob

report="$HOME/Dotfiles/chrome-profiles.txt"
profiles=("$HOME/Library/Application Support/Google/Chrome"/Profile*)
if [ "${#profiles[@]}" -eq 0 ]; then
    printf 'No Chrome profiles found.\n' >&2
    exit 1
fi

tmp=$(mktemp "${report}.XXXXXX")
trap 'if [ -n "$tmp" ]; then rm -f -- "$tmp"; fi' EXIT

for profile in "${profiles[@]}"; do
    email_address=$(jq -r '.account_info[0].email' < "$profile/Preferences")
    printf '%-35s "%s"\n' "$email_address" "$profile" >> "$tmp"
done

mv -f -- "$tmp" "$report"
tmp=
cat "$report"
