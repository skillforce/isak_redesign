#!/usr/bin/env bash
# Downloads the site back and compares every file with the build.
set -euo pipefail

lftp -c "
  open --env-password -u $FTP_USER $FTP_HOST
  mirror --parallel=3 $SITE_DIR uploaded
"
cd dist
find . -type f -print0 | xargs -0 -I{} cmp {} ../uploaded/{}
echo "$(find . -type f | wc -l) files are the same"
