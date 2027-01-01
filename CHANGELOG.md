## 0.1.1

CLI Touch can now be installed and updated with pacman, on CachyOS and Arch. The keyboard itself is the same as in 0.1.0.

If you installed 0.1.0, run `cli-touch/install.sh remove` first. Then:

    curl -LO https://github.com/plulse/cli-touch/releases/latest/download/cli-touch.asc
    sudo pacman-key --add cli-touch.asc
    sudo pacman-key --lsign-key B1D370D3A109AC1492DE50FEA858CEC68858CA13
    printf '\n[cli-touch]\nSigLevel = Required\nServer = https://github.com/plulse/cli-touch/releases/latest/download\n' | sudo tee -a /etc/pacman.conf
    sudo pacman -Syu cli-touch

Then choose CLI Touch in System Settings, Keyboard, Virtual Keyboard, also if it was chosen before. After that, `sudo pacman -Syu` keeps it up to date.

`cli-touch-0.1.1.tar.gz` still installs without pacman or a password: unpack it and run `cli-touch/install.sh`.

## 0.1.0

The first version: an on-screen keyboard for KDE Plasma on Wayland, for a computer with a touchscreen.

- Works as Plasma's own keyboard, which opens when you touch a text box, or as a panel along the bottom that you start from the menu.
- A whole PC keyboard with Ctrl, Alt, Super, the F keys and arrows, and a page with larger keys for quick typing.
- Hold a letter for accents, slide along the space bar to move the cursor, and hold keys to repeat them.
- No internet, and nothing you type is kept.

To install it, download `cli-touch-0.1.0.tar.gz`, then:

    tar xf cli-touch-0.1.0.tar.gz
    cli-touch/install.sh

Then choose CLI Touch in System Settings, Keyboard, Virtual Keyboard, or start it from the menu. `cli-touch/install.sh remove` takes it away. It needs Plasma 6 on a 64-bit Intel or AMD computer, set to a US keyboard layout.
