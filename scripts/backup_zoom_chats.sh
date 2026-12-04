#!/bin/bash

set -e

repo="$HOME/Documents/Zoom"
git -C "$repo" add -- .

status=0
git -C "$repo" diff --cached --quiet || status=$?
case "$status" in
    0) exit 0 ;;
    1) git -C "$repo" commit -m "Backup Zoom chats" ;;
    *) exit "$status" ;;
esac

git -C "$repo" push origin main
