#!/bin/bash
# Description: Check if uninstalled casks are still in Brewfile
#
# Exit codes:
#   0 - success (prints matches if any; silent if none)
#   1 - error (missing input files, etc.)

set -uo pipefail

cd "$(dirname "$0")/.." || { echo "Error: cannot cd to repo root" >&2; exit 1; }

if [[ ! -f Brewfile ]]; then
    echo "Error: Brewfile not found" >&2
    exit 1
fi

shopt -s nullglob
uninstalled_files=(uninstalled-casks*.md)
shopt -u nullglob

if (( ${#uninstalled_files[@]} == 0 )); then
    echo "Error: no uninstalled-casks*.md files found" >&2
    exit 1
fi

names=$(cut -d\" -f 2 "${uninstalled_files[@]}" | grep -vE "(\`|\#|brew)") || true

matches=""
for i in ${names}; do
    if grep -q "\"${i}\"" Brewfile; then
        matches+="${i}"$'\n'
    fi
done

printf '%s' "${matches}" > /tmp/check.txt

if [[ -n "${matches}" ]]; then
    echo "The following formulae are present in Brewfile and uninstalled-casks*.md:"
    echo "------------------------------------------------------------------------"
    printf '%s' "${matches}"
fi

exit 0
