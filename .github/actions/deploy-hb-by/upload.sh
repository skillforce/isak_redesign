#!/usr/bin/env bash
# Uploads dist/ to the host.
# Pages go last, so they never point to files that are not there yet.
# Nothing is deleted: the host keeps files that are not in the build.
set -euo pipefail

if [ -z "$LFTP_PASSWORD" ]; then
  echo "::error::Secret HB_FTP_PASSWORD is not set"
  exit 1
fi
test -s dist/index.html

lftp -c "
  open --env-password -u $FTP_USER $FTP_HOST
  cd $SITE_DIR
  mirror -R --transfer-all --no-perms --parallel=3 --exclude '\.html$' dist .
  mirror -R --transfer-all --no-perms --exclude . --include '/$' --include '\.html$' dist .
"
