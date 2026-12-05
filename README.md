# howly

**Share files between Linux and nearby iPhones, iPads and Macs**, built on top of
[owly](https://github.com/t4t5/owly). It gives you:

- a **background receiver** that drops incoming files into `~/Downloads` and
  shows **one notification per transfer** with live progress, then
  **Open** / **Show folder** (photos get a preview);
- a **share window** for the file manager: nearby devices appear as they
  answer, click one to send, a ring shows the progress;
- a **`howly-drop`** command with a live picker (↑/↓ + Enter while it is still
  searching), a progress bar, and a memory of recently used devices;
- a **right-click → Send to nearby device** entry for **Dolphin** (KDE) and
  **Nautilus** (GNOME).

> **Not affiliated with or endorsed by Apple.** "AirDrop" is a trademark of
> Apple Inc.; it is used here only to describe interoperability. howly contains
> no Apple code — it drives the open-source owly/OWL/OpenDrop stack, which
> reimplements the protocol via reverse engineering for interoperability.

## Packages

One repo, three packages:

| Package | What it is | Needs |
|---|---|---|
| `howly` | the receiver service, `howly-drop` CLI and share window (desktop-agnostic) | `owly`, `libnotify` (+ `pyside6` for the window) |
| `howly-kde` | Dolphin right-click menu | `howly`, `pyside6` |
| `howly-gnome` | Nautilus right-click menu (**experimental**) | `howly`, `python-nautilus` |

## What it needs

howly is glue; the radio work is owly's, so it only works where owly works:

- **owly** installed and pointed at a Wi-Fi card that can do **active monitor on
  5 GHz** — set `station = "wlpXXX"` in `/etc/owly/radio.toml`, check with
  `owly doctor` (should say `ready`).
- a **systemd** session + a notification daemon (any desktop).

This is **not** a "runs on every Linux / every adapter" tool — the hardware and
owly requirements are real. Tested on Arch + KDE Plasma 6 with a MediaTek
MT7612U (`mt76x2u`). The GNOME extension is provided but untested by the author.

## Install

### Arch (AUR)
```bash
yay -S howly            # core
yay -S howly-kde        # + Dolphin menu   (optional)
yay -S howly-gnome      # + Nautilus menu  (optional, experimental)
systemctl --user enable --now howly.service
```

### Any distro (per-user, no root)
```bash
git clone https://github.com/crljnlabs/howly
cd howly && ./install.sh          # installs core + menus for detected file managers
```
Uninstall: `./install.sh uninstall`

## Use

**Receive** — runs automatically after install/login; files go to `~/Downloads`,
with one notification per transfer (progress, then Open / Show folder).
`systemctl --user status howly.service` to check.

**Send**
```bash
howly-drop photo.png             # live picker: ↑/↓ + Enter, devices appear as they answer
howly-drop -r photo.png          # resend to the last device, no prompt
howly-drop --to "Mein iPhone" a b
howly-drop --clipboard           # send the clipboard (as a link if it's a URL, else as text)
howly-drop --list                # show who is nearby + recently used
```
…or right-click a file → **Send to nearby device (howly)** (Dolphin, or Nautilus →
Scripts).

howly remembers devices you successfully send to or receive from for ~10 minutes,
so repeat transfers skip the picker (`-r`, or they appear first in the list).
On the Apple device set AirDrop to **"Everyone for 10 Minutes"** and keep it awake.
**"Contacts Only" can't work:** an iPhone in that mode only answers senders that
carry an identity Apple signed for their Apple ID, which a Linux computer can't
get (owly's `docs/SPEC.md`, §7). Sending *from* the iPhone to Linux should not
be affected, since that setting decides who may send *to* the iPhone (not yet
verified on a device).

## Clipboard & configuration

Received **text** (`.txt`/`.text`/`.md`) and **pictures** can go to the
clipboard. Set `TEXT_ACTION` / `IMAGE_ACTION` in the config
(`~/.config/howly/howly.conf` per user, `/etc/howly/howly.conf` system-wide),
then run `howly reload`:

| value | behaviour |
|---|---|
| `file` | just save the file (default for pictures; headless-friendly) |
| `clipboard` | clipboard only; the notification has a **Save** button (the file is kept for a day, so Save still works) |
| `clipboard_and_file` | save the file and copy it |
| `ask` | a dialog decides (default for text) |

Received-file notifications have **Open** and **Show folder** buttons.

The same config sets `HOWLY_DIR` (download folder) and `HOWLY_NAME` (the name
others see). Clipboard support needs **wl-clipboard** (Wayland) or **xclip/xsel**
(X11) and a running display — on a true headless server use `…_ACTION=file`.

## Why a `.desktop` file?

The right-click entry is not a program — it is a small descriptor that tells the
file manager *"show an action called ‘Send to nearby device’, and run `howly-drop`
when it's clicked"*. KDE calls these KIO ServiceMenus (`.desktop`); GNOME uses
Nautilus scripts or a `nautilus-python` extension. That's all `howly-kde` /
`howly-gnome` ship.

**Entry missing in Dolphin?** Restart Dolphin after installing (`killall dolphin`)
and check *Settings → Configure Dolphin → Context Menu*. With the per-user
`install.sh` the entry runs `~/.local/bin/howly-drop` by absolute path, because
Dolphin started from Plasma usually doesn't have `~/.local/bin` on its `PATH`.

## Handy commands & reloading config

```bash
howly send FILE...   # = howly-drop (also --clipboard, -r, --to)
howly list           # nearby / recently used devices
howly name "My Linux"  # the name iPhones show for this computer (also when sending)
howly reload         # apply howly.conf changes (restarts the receiver)
howly status         # receiver status      howly log   # follow the log
```

## owly version

howly parses owly's command output, so it is tested against a specific owly
version (currently **0.5.0**). If a newer owly changes that output, howly prints
a one-line note; parsing may need a small update. The package requires
`owly>=0.5.0`.

If an owly update ever breaks howly, you can pin owly back to the tested version
until howly catches up — build that tag from source:
```bash
git clone https://github.com/t4t5/owly && cd owly
git checkout v0.5.0
makepkg -si
```
(or reinstall a cached package with `pacman -U`). Then it won't upgrade until you
choose to.

## Accepting files (trust)

By default the receiver accepts from anyone (`ACCEPT_MODE=auto`). You can gate it
in `howly.conf`:

| `ACCEPT_MODE` | behaviour |
|---|---|
| `auto` (default) | accept everyone straight into `~/Downloads` |
| `ask` | hold each file, pop a dialog to accept or reject |
| `known` | auto-accept trusted senders, ask for the rest |

Manage trusted senders:
```bash
howly trust "Mein iPhone"     # or answer "always accept" at the first prompt
howly trusted                 # list    howly untrust "Mein iPhone"   # remove
```

**Honest limitation:** `known` matches the device **name**, which an attacker can
spoof — so it is a *convenience* (fewer prompts), **not** a security boundary.
Real, spoof-proof device trust needs owly to expose the sender's key fingerprint
(trust-on-first-use, like SSH `known_hosts`); requested upstream in
[t4t5/owly#159](https://github.com/t4t5/owly/issues/159). In `ask`/`known` mode
files first land in a quarantine folder
(`~/.cache/howly/inbox`) and only move to `~/Downloads` once accepted.

## Publishing to the AUR (for maintainers)

The GitHub repo holds the source; the AUR holds the `PKGBUILD`. To publish:

1. Tag a release on GitHub (`v0.1.0`) so the `source=` tarball URL resolves.
2. In `packaging/aur/`, set the real `url=` and generate metadata:
   `makepkg --printsrcinfo > .SRCINFO`.
3. Push `PKGBUILD`, `.SRCINFO` and `howly.install` to
   `ssh://aur@aur.archlinux.org/howly.git`.

A single `PKGBUILD` with `pkgname=('howly' 'howly-kde' 'howly-gnome')` yields all
three packages under one AUR base.

## License

MIT (this project). owly is MIT; OWL and OpenDrop are GPLv3. howly only invokes
`owly` as a separate program.
