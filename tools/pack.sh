#!/bin/sh
# tools/pack.sh 0.1.0: packs the built cli-touch for a release, into dist/.
set -eu
cd "$(dirname "$0")/.."
rm -rf dist
mkdir -p dist/cli-touch
cp -r cli-touch cli-touch.desktop install.sh README.md LICENSE licences dist/cli-touch/
tar czf "dist/cli-touch-$1.tar.gz" --owner=0 --group=0 --numeric-owner -C dist cli-touch
rm -r dist/cli-touch
cd dist && sha256sum "cli-touch-$1.tar.gz" > SHA256SUMS
