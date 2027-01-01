#!/bin/bash
# Packs the built cli-touch as an Arch package and the signed list that pacman reads, into dist/. Run it as a normal user on Arch.
# It signs with the only secret key in the user's keyring.
set -euo pipefail
cd "$(dirname "$0")/.."
key=$(gpg --batch --with-colons -K | awk -F: '/^fpr/{print $10; exit}')
[ -n "$key" ] || { echo "There is no signing key."; exit 1; }
(cd packaging/arch && makepkg --noconfirm --force --sign --key "$key")
mkdir -p dist
cp packaging/arch/*.pkg.tar.zst packaging/arch/*.pkg.tar.zst.sig dist/
cd dist
repo-add --sign --key "$key" cli-touch.db.tar.gz ./*.pkg.tar.zst
# These are links. A release can only hold files.
for f in cli-touch.db cli-touch.files; do
    cp --remove-destination "$(readlink -f $f)" $f
    cp --remove-destination "$(readlink -f $f.sig)" $f.sig
    rm $f.tar.gz $f.tar.gz.sig
done
ls -l
