#!/bin/bash
# As root on Arch, for desktop.yml: packs the built cli-touch, signs it with SIGNING_KEY, and installs it. Without a key it makes one for the test.
set -euo pipefail
cd "$(dirname "$0")/.."
chmod +x cli-touch
useradd -m builder
chown -R builder .
public=packaging/cli-touch.asc
if [ -n "${SIGNING_KEY:-}" ]; then
    printf %s "$SIGNING_KEY" | tr -d '[:space:]' | base64 -d | su builder -c 'gpg --batch --import'
else
    su builder -c "gpg --batch --passphrase '' --quick-gen-key 'Only for a test' ed25519 sign never"
    public=/tmp/test.asc
    su builder -c 'gpg --batch --armor --export' > $public
fi
unset SIGNING_KEY
su builder -c packaging/arch-source.sh
# The key isn't needed any more, so nothing that runs after this can read it.
su builder -c 'gpgconf --kill all'
rm -rf /home/builder/.gnupg
# Installs it with the public key that users are given, so a wrong key stops here.
packaging/arch-check.sh $public
cmp cli-touch /usr/bin/cli-touch
cp $public dist/cli-touch.asc
