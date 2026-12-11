#!/bin/bash

set -e

repo="$HOME/Dotfiles"
git -C "$repo" pull

paths=()
while IFS= read -r source || [ -n "$source" ]; do
    if [[ "$source" =~ ^[[:space:]]*(#|$) ]]; then
        continue
    fi
    source=${source%/}
    rsync -aq -- "$source" "$repo/"
    path=${source##*/}
    tracked=$(git --literal-pathspecs -C "$repo" ls-files -- "$path")
    if [ -z "$tracked" ]; then
        ignore_status=0
        git -C "$repo" check-ignore --quiet -- "$path" || ignore_status=$?
        case "$ignore_status" in
            0)
                printf 'Skipping ignored Git path: %s\n' "$path"
                continue
                ;;
            1) ;;
            *) exit "$ignore_status" ;;
        esac
    fi
    paths+=("$path")
done < "$repo/dotfiles.txt"

if [ "${#paths[@]}" -gt 0 ]; then
    git --literal-pathspecs -C "$repo" add -- "${paths[@]}"
    status=0
    git --literal-pathspecs -C "$repo" diff --cached --quiet -- "${paths[@]}" || status=$?
    case "$status" in
        0) ;;
        1)
            git --literal-pathspecs -C "$repo" commit --only \
                -m "${1:-Updating dotfiles with latest changes.}" -- "${paths[@]}"
            git -C "$repo" push
            ;;
        *) exit "$status" ;;
    esac
fi

rsync -aq -- "$HOME/Documents/" "$HOME/Google_Drive/Documents/"
