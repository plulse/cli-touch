# CLI Touch

An on-screen keyboard for KDE Plasma on Wayland, made for a touchscreen with CachyOS. It is written in [Blood](https://github.com/anomalyco/blood) 0.0.30, and the only library it links is the C library.

## Two ways to use it

- **As Plasma's own keyboard:** choose CLI Touch in System Settings, Keyboard, Virtual Keyboard. It opens when you touch a text box. Plasma allows one of these at a time, so this takes the place of Fcitx if that is chosen there.
- **As a panel:** start CLI Touch from the menu. It stays along the bottom, windows make room for it, and Hide turns it into a small button in the corner. Starting it again shows or hides it.

## Keys

- **PC page:** a whole US keyboard. A key is down for as long as the finger is on it, so it repeats and works in games.
- **Big page:** larger keys, as on a phone. Hold a letter for its number, symbol and accents, and slide along the space bar to move the cursor.
- **Ctrl, Alt, Shift, AltGr:** tap for the next key, tap twice to lock (on the Big page, two quick taps on Shift give capitals), or hold with another finger.
- **Super:** tap for the menu. Hold it for half a second to use it with the next key.
- **Fn:** Home, End, Page Up and Down, Insert, sound and music keys, and Size.

Its two settings, the size and the page, are in `~/.config/cli-touch`. It has no internet access, and it remembers nothing that is typed.

## Installing

**With pacman, on CachyOS and Arch.** From the first version after 0.1.0. Trust this project's key, then add its package source. After that, `sudo pacman -Syu` keeps it up to date.

    curl -LO https://github.com/plulse/cli-touch/releases/latest/download/cli-touch.asc
    sudo pacman-key --add cli-touch.asc
    sudo pacman-key --lsign-key B1D370D3A109AC1492DE50FEA858CEC68858CA13
    printf '\n[cli-touch]\nSigLevel = Required\nServer = https://github.com/plulse/cli-touch/releases/latest/download\n' | sudo tee -a /etc/pacman.conf
    sudo pacman -Syu cli-touch

If it was installed from the download below before, run `cli-touch/install.sh remove` first, because that copy would be used instead. Then choose CLI Touch again in System Settings.

**From the download, without a password.** Get `cli-touch-<version>.tar.gz` from [Releases](https://github.com/plulse/cli-touch/releases/latest), then:

    tar xf cli-touch-*.tar.gz
    cli-touch/install.sh

It installs for you only, in `~/.local`. To update, do the same with the newer file. `cli-touch/install.sh remove` takes it away.

GitHub builds each release and signs a statement of which code it came from. To check that: `gh attestation verify cli-touch-*.tar.gz --repo plulse/cli-touch`.

## Building

    blood test
    BLOOD_CPU=generic blood build -o cli-touch
    ./install.sh

Plasma only lets a program type if its `.desktop` file says so and gives its exact path, so it has to be installed to run.

## Files

- `keys.blood`: the pages and their keys.
- `board.blood`: what touches do. It knows nothing of screens, so the tests cover it fully.
- `paint.blood`, `look.blood`: drawing letters and keys.
- `wire.blood`, `sys.blood`, `app.blood`: speaking Wayland, without a library for it.
- `main.blood`: starting, waiting for touches, and the commands.
- `settings.blood`: the settings file.
- `hack.blood`: the Hack font, made by `tools/font.sh`.

## Good to know

- The keys are US keys, so the keyboard layout in Plasma should be a US one.
- Plasma takes three or more fingers at once as a gesture, so the third finger doesn't type.
