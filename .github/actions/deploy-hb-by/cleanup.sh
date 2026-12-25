#!/usr/bin/env bash
# Deletes files from _astro/ that have been out of use for a week.
# The host does not know when a file went out of use, so the dates are kept
# in a list next to the folder of the site, where visitors cannot open it.
set -euo pipefail
export LC_ALL=C

keep_seconds=$((7 * 24 * 60 * 60))
now=$(date +%s)
list=".unused-$SITE_DIR.txt"
open="open --env-password -u $FTP_USER $FTP_HOST"

test -d dist/_astro
work=$(mktemp -d)
touch "$work/delete" "$work/keep"

lftp -c "$open; cd $SITE_DIR/_astro; cls -1 -F" > "$work/host"
# There is no list before the first cleanup.
lftp -c "$open; get $list -o $work/list" || touch "$work/list"

# Only plain file names; folders and anything unusual stay.
{ grep -E '^[A-Za-z0-9_][A-Za-z0-9._~-]*$' "$work/host" || true; } | sort > "$work/files"
find dist/_astro -type f -printf '%P\n' | sort > "$work/build"
comm -23 "$work/files" "$work/build" > "$work/unused"

awk -v now="$now" -v keep="$keep_seconds" -v dir="$work" '
  FILENAME == ARGV[1] { since[$2] = $1; next }
  {
    start = ($1 in since) ? since[$1] : now
    if (now - start >= keep) print "rm " $1 > (dir "/delete")
    else print start, $1 > (dir "/keep")
  }
' "$work/list" "$work/unused"

if [ -s "$work/delete" ]; then
  { echo "$open"; echo "cd $SITE_DIR/_astro"; cat "$work/delete"; } > "$work/commands"
  lftp -f "$work/commands"
fi
lftp -c "$open; put $work/keep -o $list"

echo "Deleted: $(wc -l < "$work/delete"), waiting for a week: $(wc -l < "$work/keep")"
