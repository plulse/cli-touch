#!/bin/sh
# Installs CLI Touch for this user only, so it needs no password. `./install.sh remove` takes it away again.
set -e
cd "$(dirname "$0")"
bin="$HOME/.local/bin"
apps="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
refresh() { command -v kbuildsycoca6 >/dev/null && kbuildsycoca6 >/dev/null 2>&1 || true; }
if [ "$1" = remove ]; then
    "$bin/cli-touch" quit 2>/dev/null || true
    rm -f "$bin/cli-touch" "$apps/cli-touch.desktop"
    refresh
    echo "CLI Touch is removed. Its settings are still in ~/.config/cli-touch"
    exit 0
fi
[ -f cli-touch ] || { echo "cli-touch isn't built yet: blood build -o cli-touch"; exit 1; }
mkdir -p "$bin" "$apps"
install -m 755 cli-touch "$bin/cli-touch.new"
mv "$bin/cli-touch.new" "$bin/cli-touch"
# The desktop only lets a program type if it is at the path that its .desktop file says.
sed "s|^Exec=.*|Exec=$(realpath "$bin/cli-touch")|" cli-touch.desktop > "$apps/cli-touch.desktop"
refresh
echo "Installed. Open System Settings, Keyboard, Virtual Keyboard, and choose CLI Touch."
echo "Or start CLI Touch from the menu to have it as a panel."
