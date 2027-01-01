pacman -Syu --noconfirm --needed kwin spectacle foot python ttf-dejavu mesa >/dev/null 2>&1
export XDG_RUNTIME_DIR=$(mktemp -d) HOME=$(mktemp -d) LANG=C.UTF-8
export QT_ASSUME_STDERR_HAS_CONSOLE=1 QT_FORCE_STDERR_LOGGING=1 QT_LOGGING_RULES="kwin*.debug=true"
ls -la /dev/dri; getcap /usr/bin/kwin_wayland
A="--width 1280 --height 800 --socket wayland-0"
t() { echo "##### $1"; shift; timeout -k 1 14 dbus-run-session -- env "$@" bash -c 'kwin_wayland --virtual --width 1280 --height 800 --socket wayland-0 >/tmp/o 2>&1 & sleep 4; export WAYLAND_DISPLAY=wayland-0; foot sh -c "sleep 9" 2>/dev/null & sleep 1; QT_QPA_PLATFORM=wayland timeout 6 spectacle -b -n -f -o /tmp/s.png 2>&1 | tail -3; ls -la /tmp/s.png; cksum /tmp/s.png; rm -f /tmp/s.png'; grep -a -v 'XKB\|^>\|xkb\|keysym' /tmp/o | tail -14; rm -f $XDG_RUNTIME_DIR/wayland-0*; }
t plain A=1
t soft LIBGL_ALWAYS_SOFTWARE=1
