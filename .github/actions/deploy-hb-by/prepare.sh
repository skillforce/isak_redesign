#!/usr/bin/env bash
# Installs lftp and makes it trust the certificate of the host.
set -euo pipefail

sudo apt-get update -qq
sudo apt-get install -qq -y lftp

# The certificate is issued for this name, but DNS does not know it.
echo "$FTP_IP $FTP_HOST" | sudo tee -a /etc/hosts

# The host does not send the intermediate certificate.
ca="$RUNNER_TEMP/ca.pem"
cp /etc/ssl/certs/ca-certificates.crt "$ca"
for name in yr1 yr2 yr3; do
  curl -sSf "https://letsencrypt.org/certs/gen-y/int-$name.pem" >> "$ca"
done

cat > ~/.lftprc <<EOF
set cmd:fail-exit yes
set ftp:ssl-force yes
set ftp:ssl-protect-data yes
set ssl:ca-file $ca
set net:timeout 20
set net:max-retries 4
set xfer:use-temp-file yes
EOF
