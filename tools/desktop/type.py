"""Types on a virtual Plasma by touch, for run.sh. `plasma`: as Plasma's own keyboard. `panel`: started by hand. `download`: the same, from ~/.local."""
import os, subprocess, sys, time
from drive import W, KB, shot

part = sys.argv[1]
plasma = part == 'plasma'
out = f"{os.environ['HOME']}/{part}.txt"
pic = lambda n: shot(f"{os.environ['SHOTS']}/{part}-{n}.png")


def until(what, f, secs=10):
    end = time.time() + secs
    while not f():
        if time.time() > end:
            pic('failed')
            sys.exit(f'Waited {secs} seconds for this: {what}')
        time.sleep(.1)


def typed():
    return open(out).read() if os.path.exists(out) else ''


def enter():
    """Ends the line. The editor also has to save."""
    k.tap('Enter')
    if plasma:
        k.tap('Ctrl'); k.tap('s')


def visible():
    r = subprocess.run('busctl --user get-property org.kde.KWin /VirtualKeyboard org.kde.kwin.VirtualKeyboard visible',
                       shell=True, capture_output=True, text=True)
    return r.stdout.strip() == 'b true'


def running():
    return [p for p in os.listdir('/proc') if p.isdigit() and os.path.exists(f'/proc/{p}/exe')
            and os.readlink(f'/proc/{p}/exe') == exe]


# KWin can refuse at first, while it is still reading the .desktop files.
w = None
for _ in range(50):
    try:
        w = W()
        break
    except (TypeError, OSError):
        time.sleep(.2)
if not w:
    sys.exit('KWin does not let the test touch the screen.')

exe = os.path.realpath(os.environ['HOME'] + '/.local/bin/cli-touch') if part == 'download' else '/usr/bin/cli-touch'
if plasma:
    # A text editor, since a terminal doesn't ask for a keyboard when it is touched.
    open(out, 'w').close()
    app = subprocess.Popen(['kwrite', out], env={**os.environ, 'QT_QPA_PLATFORM': 'wayland'}, stderr=subprocess.DEVNULL)
else:
    # cat writes each line once Enter is pressed.
    app = subprocess.Popen(['foot', '-e', 'sh', '-c', f'cat > {out}'], stderr=subprocess.DEVNULL)
time.sleep(4 if plasma else 2)
k = KB(w, 1280, 800, 320)
if plasma:
    until('CLI Touch to be started by Plasma', running)
    pic('before')
    assert not visible(), 'The keyboard is open before anything was touched.'
    w.tap(640, 300)
    until('the keyboard to open when the text is touched', visible)
else:
    subprocess.Popen([exe])
    until('the panel to start', running)
    time.sleep(1.5)
time.sleep(.5)
pic('open')

k.type('hello')
k.tap(' ')
k.tap('Shift'); k.type('w')
k.type('orld')
k.tap('Shift'); k.tap('1')
enter()
until('hello World! to arrive', lambda: typed() == 'hello World!\n')
# A key goes on for as long as it is held, and stops when it is let go.
w.down(*k.at('z')); time.sleep(1); w.up()
time.sleep(.5)
enter()
until('the held key to arrive', lambda: typed().count('\n') == 2)
z = typed().split('\n')[1]
assert len(z) > 3 and set(z) == {'z'}, f'Holding z typed {z!r}'
k.tap('a'); k.tap('b'); k.tap('Bksp'); enter()
until('Bksp to take away the b', lambda: typed().split('\n')[2:] == ['a', ''])
pic('typed')

k.tap('Hide')
if plasma:
    until('Hide to close the keyboard', lambda: not visible())
    w.tap(640, 300)
    until('it to open again', visible)
else:
    time.sleep(.5)
    pic('hidden')
    w.tap(1244, 764)
time.sleep(.5)
k.type('again')
enter()
until('typing after Hide', lambda: typed().split('\n')[3:] == ['again', ''])
# Closing it needs a modifier to work in both.
if plasma:
    k.tap('Alt'); k.tap('F4')
else:
    k.tap('Ctrl'); k.tap('d')
until('the window to close', lambda: app.poll() is not None)
print(typed(), end='')
