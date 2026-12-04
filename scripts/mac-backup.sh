#!/bin/bash

usage() {
    printf 'Usage: %s [--dry-run] TARGETS_FILE [DESTINATION]\n' "${0##*/}"
    printf 'DESTINATION must be a folder directly under /Volumes/T7_Shield.\n'
    printf 'If omitted, DESTINATION defaults to PERSONAL_BACKUP_LOCATION.\n'
}

rsync_options=(-rt --itemize-changes --stats)
dry_run=0
case ${1-} in
    --dry-run)
        rsync_options+=(--dry-run)
        shift
        dry_run=1
        ;;
    -h|--help)
        usage
        exit 0
        ;;
esac

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
    usage >&2
    exit 2
fi

input_file=$1
backup_dir=${2-${PERSONAL_BACKUP_LOCATION-}}
backup_dir=${backup_dir%/}
mount_point=/Volumes/T7_Shield
folder=${backup_dir#"$mount_point"/}

if [ ! -f "$input_file" ] || [ ! -r "$input_file" ]; then
    printf 'Cannot read target list: %s\n' "$input_file" >&2
    exit 2
fi

if [[ "$backup_dir" != "$mount_point/"* || -z "$folder" ||
      "$folder" == */* || "$folder" == . || "$folder" == .. ]]; then
    usage >&2
    exit 2
fi

if ! mount | awk -v path="$mount_point" \
    '$2 == "on" && $3 == path { mounted = 1 } END { exit !mounted }'; then
    printf 'Drive is not mounted at %s\n' "$mount_point" >&2
    exit 1
fi

if [ -L "$backup_dir" ] || { [ -e "$backup_dir" ] && [ ! -d "$backup_dir" ]; }; then
    printf 'Destination must be a real directory: %s\n' "$backup_dir" >&2
    exit 1
fi

sources=()
status=0
while IFS= read -r source || [ -n "$source" ]; do
    source=${source%$'\r'}
    if [[ "$source" =~ ^[[:space:]]*(#|$) ]]; then
        continue
    fi
    source=${source%/}
    if [[ "$source" != /* ]]; then
        printf 'Expected an absolute source path: %s\n' "$source" >&2
        status=1
    elif [ -L "$source" ]; then
        printf 'Source is a symlink. List its resolved path: %s\n' "$source" >&2
        status=1
    elif [ ! -e "$source" ]; then
        printf 'Skipping missing path: %s\n' "$source" >&2
    else
        sources+=("$source")
    fi
done < "$input_file"

if [ "$status" -ne 0 ]; then
    exit "$status"
fi
if [ "${#sources[@]}" -eq 0 ]; then
    printf 'No available sources in %s\n' "$input_file" >&2
    exit 1
fi

if [ "$dry_run" -eq 0 ]; then
    mkdir -p "$backup_dir" || exit 1
fi

set -o pipefail
trap 'exit 130' INT

rsync "${rsync_options[@]}" \
    --exclude='.DS_Store' \
    --exclude='/Movies/TV/' \
    --exclude='/Music/Music/' \
    --exclude='/Music/Logic/' \
    --exclude='/Music/GarageBand/' \
    --exclude='ZOOM_EXPORTS/' \
    --exclude='node_modules/' \
    --exclude='**/Workspace/Go*' \
    "${sources[@]}" "$backup_dir/" |
    awk '
        /^(Total file size|Total transferred file size|Unmatched data|Matched data|File list size|Total sent|Total received): [0-9]+ B$/ {
            split($0, fields, ": ")
            size = fields[2] + 0
            split("B KB MB GB TB PB", units, " ")
            unit = 1
            while (size >= 1000 && unit < 6) {
                size /= 1000
                unit++
            }
            if (unit > 1) {
                printf "%s: %.2f %s\n", fields[1], size, units[unit]
                fflush()
                next
            }
        }
        { print; fflush() }
    '
