#!/bin/bash
# As root on Arch, after arch-source.sh: adds dist/ to pacman the way the README says, and installs from it.
# $1 is the public key.
set -euo pipefail
cd "$(dirname "$0")/.."
pacman-key --init >/dev/null 2>&1
install_it() {
    printf '\n[cli-touch]\nSigLevel = Required\nServer = file://%s\n' "$PWD/dist" > /tmp/source
    cat /etc/pacman.conf /tmp/source > /tmp/pacman.conf
    pacman --config /tmp/pacman.conf -Sy --noconfirm cli-touch
}
if install_it; then echo "It was installed without its key being trusted."; exit 1; fi
key=$(gpg --batch --with-colons --show-keys "$1" | awk -F: '/^fpr/{print $10; exit}')
pacman-key --add "$1"
pacman-key --lsign-key "$key"
install_it
pacman -Q cli-touch
if ldd /usr/bin/cli-touch | grep 'not found'; then exit 1; fi
