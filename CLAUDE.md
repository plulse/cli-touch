# CLI Touch

An on-screen keyboard for KDE Plasma on Wayland (CachyOS), written in Blood. `README.md` says what it does, what each file is for and how to build it. CLI Launcher (`plulse/cli-launcher`), CLI Desktop (`plulse/cli-desktop`), CLI Keyboard (`plulse/cli-keyboard`), CLI Dictionary (`plulse/cli-dictionary`) and CLI GIFs (`plulse/cli-gifs`) are its siblings, each worked on in its own threads of the same project.

## The same in all six apps

CLI Launcher, CLI Desktop, CLI Keyboard, CLI Dictionary, CLI GIFs and CLI Touch carry this part word for word. Change it in `plulse/cli-launcher` first, then start a thread for each of the other five apps to copy it.

- **Pushing:** finished, tested commits go to `main` without asking. Push once per finished update, not after each step, and to one branch at a time, so that GitHub doesn't test the same code twice. Try things out on a separate branch. No pull requests unless asked, and never rewrite history or move a tag without asking.
- **Versions:** up 0.1 for features, 0.0.1 for fixes. Nothing else.
- **Testing:** GitHub tests every push that changes more than text. Each change is tested once: a release uses the pass that same code already has, on any branch, and only runs what is missing. Run the tests a change needs here before pushing, a new test alone before the rest, and look at pictures of any screen that changed. Slow tests that only matter to a release run before a release.
- **When a test fails on GitHub:** read the full log and any crash log before changing anything, and have the test print them if it doesn't. If the cause is still not clear, try several fixes at once on a separate branch, instead of one after another.
- **Virtual phone:** Android's emulator 37.3 crashes when an app is left, as Android saves a picture of it. It isn't the app's fault. So a phone test first makes a small helper app the phone's owner (`dpm set-device-owner`), which forbids those pictures with `setScreenCaptureDisabled`. `phone/pebble` and `install` in `phone/test.py` in `plulse/cli-launcher` show how. A phone test without that leaves the app last, after everything else is checked.
- **Releasing:** only when the owner says so, such as "release 1.15.0". Yes to a feature or a plan is not yes to a release. GitHub builds, signs, checks and publishes. Then download the published file, check its version, key and permissions, and only then say it can be installed.
- **After each release:** once it is checked, review it in the same reply: what was done, how it was done, how long each part took, what went wrong or was done twice, and what would make the next one quicker or better. Measure from the run times, commits and the thread's record, and say what is an estimate. Keep it to about a page, with at most three improvements, best first, and what each would save. Say so if there are none. Don't make them until the owner picks. If one would help the other apps, start a thread for each of them once it is picked.
- **Waiting:** wait to be told when a run is finished instead of checking again and again, because each check rereads the whole conversation. If nothing will tell you, set one check-in for just after the run should end. The usual times are under Building and testing, Tests or Releasing below.
- **Replies:** tag important claims 🟢 **[Certain]** with hard evidence, 🟡 **[Likely]** for a strong inference, 🔴 **[Guessing]** when filling a gap. Use APA references for outside sources. Point out better options. Any length is fine, but don't repeat things at the end. Say plainly what was not tested, and what the owner has to try.
- **Public repository:** never commit signing keys, real names, email addresses or real notes. Test data is made up.
- **Keys:** the signing key stays the same for good, or installed copies can't update.
- **Threads:** work happens in threads of the **CLI apps** project. Start a new thread for each app and batch of work, named after it, such as "Launcher 1.16: checklists on PC".
- **New app:** at the start, ask the owner for all of its setup in one list: the repository, the Claude app's access to it as a step of its own, the signing key as a secret, and any website the building needs. As soon as the repository exists, check that it can be pushed to, and say so straight away if it can't. Build what doesn't need them meanwhile.
- **Shared tables:** when numbers in `answers/` in `plulse/cli-launcher` are new or change, the owner checks them before the other apps start to copy them.
- **Shared notes file:** its rules are in `notes-format/` in `plulse/cli-launcher`. Change them there first.

## Only here

- **Privacy:** a keyboard sees everything typed. It uses no internet and writes down nothing but its two settings.
- **No key may stay down.** Whatever the fingers do, hiding or closing has to let go of every key. `nothing stays down` in `board_tests.blood` checks that with random touches.
- **Blood only.** The C library is the one thing linked. Blood's own `ui` package has no touch input, so it isn't used.
- **Look:** black and green, the Hack font and every key separate, as in CLI Keyboard.
- **Blood changes often** and promises nothing before 1.0. The version is in `test.yml`, `README.md` and `package.lock`. Change it in a commit of its own.
- **The version** is in `package.blood` and `main.blood`. It is also the first heading of `CHANGELOG.md`.

## Tests

- Before pushing: `blood check` and `blood test` (seconds). One test: `blood test 'touch.<name>'`. After a change to touches: `blood test 'touch.nothing stays down' --seeds 2000` (about 10 seconds).
- GitHub runs the same on every push that changes more than text (`test.yml`, half a minute).
- A push that changes the program or its packaging also runs `desktop.yml` (2 to 3 minutes, so check in after 3): it builds the downloads, installs them on Arch, and types with them on a virtual Plasma by touch, as Plasma's own keyboard and as a panel. Its pictures are kept with the run as `plasma-pictures`, with small copies in the log: save the log of the `plasma` job and run `python3 tools/desktop/pictures.py read <log> <folder>`. `tools/desktop/run.sh <folder> [tar.gz]` is the test. It needs a container with KWin, kwrite and foot, and `--cap-add SYS_NICE`. KWin 6.8 also needs a graphics card, so GitHub loads a pretend one (`vgem`), and pictures are taken with Spectacle. Older ones can use Xvfb and ImageMagick instead. The cloud sessions can't reach Arch's packages, but Ubuntu 26.10 has Plasma 6.7 too: the Dockerfiles are in the project's files, in `touch-0.1.0/desktop-test/`.
- For a change to the window, typing or drawing, look at those pictures, and add what is new to `tools/desktop/type.py`.
- What only the real computer shows: CachyOS, a real touchscreen, the lock screen, two screens, and Fcitx beside it.

## Releasing

1. Set the version in `package.blood` and `main.blood`, and add a heading at the top of `CHANGELOG.md`. The text under it becomes the release notes.
2. Push `main`. Its Test has to have passed or still be running (`tools/tested.sh test` says which).
3. Run the Release workflow on `main`. It checks the signing key, builds and signs, installs and types as `desktop.yml` does, waits for the test, checks GitHub's statement about the files, and publishes those same files. It takes about 3 minutes, so check in after 4. If the version is already published, it only tries the build.
4. Download the published files. Check `SHA256SUMS`, the three pacman signatures against `packaging/cli-touch.asc`, and GitHub's statement with `gh attestation verify`. That last one needs `--bundle` here, with what `gh api repos/plulse/cli-touch/attestations/sha256:<sum>` says.

The `SIGNING_KEY` secret is `gpg --export-secret-keys | base64 -w0` of the key in `packaging/cli-touch.asc`. It signs the pacman package and its list.

## Things that were hard to find

- KWin lets a program type only if an installed `.desktop` file names its exact path and `org_kde_kwin_fake_input`. Just after installing it can say no at first, so a panel tries again for 5 seconds.
- KWin lets its own chosen keyboard type without that permission, so only the panel tests it.
- KWin shows the keyboard by itself only if the last input was a touch or a pen.
- KWin takes three fingers at once as a gesture and cancels the touches.
- A `priv fn T.f` in Blood can only be used in its own file.
