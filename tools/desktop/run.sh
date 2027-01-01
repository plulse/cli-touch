#!/bin/bash
# tools/desktop/run.sh <folder for pictures> [cli-touch-<version>.tar.gz]
# As root, in a container with KWin: types with the installed CLI Touch on a virtual Plasma, by touch, and checks what arrived.
# First as Plasma's own keyboard, then as a panel. Then, if given, the tar.gz is installed as people do it, and used as a panel.
# KWin's permissions stay on, so a panel fails if its .desktop file doesn't let it type. Plasma's own keyboard always may.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"
export SHOTS=$(realpath "$1") PYTHONPATH=$here PYTHONDONTWRITEBYTECODE=1
tar=${2:+$(realpath "$2")}
export XDG_RUNTIME_DIR=$(mktemp -d) HOME=$(mktemp -d) LANG=C.UTF-8 WAYLAND_DISPLAY=wayland-0
chmod 700 "$XDG_RUNTIME_DIR"
# The test touches the screen through KWin, which has to allow that too. KWin goes by the program's path, so it gets its own Python.
cp "$(readlink -f "$(command -v python3)")" /usr/bin/cli-touch-test
printf '[Desktop Entry]\nType=Application\nName=Touches for the test\nExec=/usr/bin/cli-touch-test\nX-KDE-Wayland-Interfaces=org_kde_kwin_fake_input\n' \
    > /usr/share/applications/cli-touch-test.desktop
# KWin 6.8 only draws with a graphics card, which can be a pretend one (the vgem module). Older ones can use a window on Xvfb instead.
xvfb=
if ls /dev/dri/renderD* >/dev/null 2>&1; then
    export SCREEN='--virtual'
else
    Xvfb :9 -screen 0 1280x800x24 >/dev/null 2>&1 &
    xvfb=$!
    export SCREEN='--x11-display :9' KWIN_COMPOSE=Q
    sleep 1
fi
trap '[ -z "$xvfb" ] || kill $xvfb; rm -f /usr/bin/cli-touch-test /usr/share/applications/cli-touch-test.desktop' EXIT
# Otherwise KWin's messages go to the system's log.
export QT_FORCE_STDERR_LOGGING=1

# one <name>: a fresh Plasma for each part
one() {
    echo "== $1"
    kbuildsycoca6 >/dev/null 2>&1 || true
    if timeout -k 2 60 dbus-run-session -- bash -c '
        QT_LOGGING_RULES="kwin_virtualkeyboard.debug=true" \
            DISPLAY=${SCREEN##* } kwin_wayland $SCREEN --width 1280 --height 800 --socket wayland-0 >"$SHOTS/'"$1"'-kwin.log" 2>&1 &
        kwin=$!
        for _ in $(seq 50); do [ -S "$XDG_RUNTIME_DIR/wayland-0" ] && break; sleep .2; done
        cli-touch-test "'"$here"'/type.py" '"$1"'; said=$?
        kill $kwin; wait $kwin; exit $said' ; then
        echo "== $1: passed"
    else
        echo "::error::Typing failed: $1"
        grep -v 'XKB\|cursor\|xkb\|^>' "$SHOTS/$1-kwin.log" | tail -40
        exit 1
    fi
    rm -f "$XDG_RUNTIME_DIR"/wayland-0*
}

mkdir -p "$HOME/.config"
printf '[Wayland]\nInputMethod=/usr/share/applications/cli-touch.desktop\nVirtualKeyboardEnabled=true\n' > "$HOME/.config/kwinrc"
one plasma
rm "$HOME/.config/kwinrc"
one panel
if [ -n "$tar" ]; then
    mkdir "$HOME/download"
    tar xzf "$tar" -C "$HOME/download"
    "$HOME/download/cli-touch/install.sh"
    one download
    "$HOME/download/cli-touch/install.sh" remove
    [ ! -e "$HOME/.local/bin/cli-touch" ] || { echo "::error::It was not removed."; exit 1; }
fi
