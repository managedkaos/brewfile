#!/bin/bash

destination="$HOME/Library/CloudStorage/OneDrive-Personal/Notes/scripts"
if [ ! -d "$destination" ] || [ ! -w "$destination" ]; then
    printf 'Bash backup destination is unavailable: %s\n' "$destination" >&2
    exit 1
fi

status=0
for name in .bash_aliases .bash_completion .bash_functions .bash_profile .bash_ssh_aliases .bash_eternal_history; do
    cp -v -- "$HOME/$name" "$destination/my${name}.txt" || status=1
done
exit "$status"
