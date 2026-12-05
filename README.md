# howly

**AirDrop-compatible file sharing for Linux**, built on top of
[owly](https://github.com/t4t5/owly). It gives you:

- a **background receiver** that drops incoming files into `~/Downloads` and
  shows a **desktop notification** for each one;
- a **`howly-drop`** command that lists nearby devices, remembers the ones you
  recently used, and shows a **progress bar** while sending;
- a **right-click → Send** entry for **Dolphin** (KDE) and **Nautilus** (GNOME).

> **Not affiliated with or endorsed by Apple.** "AirDrop" is a trademark of
> Apple Inc.; it is used here only to describe interoperability. howly contains
> no Apple code — it drives the open-source owly/OWL/OpenDrop stack, which
> reimplements the protocol via reverse engineering for interoperability.

## Packages

One repo, three packages:

| Package | What it is | Needs |
|---|---|---|
| `howly` | the receiver service + `howly-drop` CLI (desktop-agnostic) | `owly`, `libnotify` |
| `howly-kde` | Dolphin right-click menu | `howly` |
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
with a notification per file. `systemctl --user status howly.service` to check.

**Send**
```bash
howly-drop photo.png             # pick a device (recently used ones first)
howly-drop -r photo.png          # resend to the last device, no prompt
howly-drop --to "Mein iPhone" a b
howly-drop --clipboard           # send the clipboard (as a link if it's a URL, else as text)
howly-drop --list                # show who is nearby + recently used
```
…or right-click a file → **Send via AirDrop (howly)** (Dolphin, or Nautilus →
Scripts).

howly remembers devices you successfully send to or receive from for ~10 minutes,
so repeat transfers skip the picker (`-r`, or they appear first in the list).
On the Apple device set AirDrop to **"Everyone for 10 Minutes"** and keep it awake.

## Clipboard & configuration

Received **text files** (`.txt`/`.text`/`.md`) can go straight to the clipboard.
Set `TEXT_ACTION` in the config (`/etc/howly/howly.conf` system-wide, or
`~/.config/howly/howly.conf` per user), then restart the service:

| `TEXT_ACTION` | behaviour |
|---|---|
| `ask` (default) | pop a dialog: clipboard or keep file (needs a desktop) |
| `clipboard` | copy to clipboard, drop the file — no dialog |
| `file` | always keep the file — headless-friendly |

Received **images** can also go to the clipboard — `IMAGE_ACTION=clipboard`
(clipboard only), `clipboard_and_file` (both), or `ask`. Received-file
notifications have **Open** and **Show folder** buttons.

The same config sets `AIRDROP_DIR` (download folder) and `AIRDROP_NAME` (the name
others see). Clipboard support needs **wl-clipboard** (Wayland) or **xclip/xsel**
(X11) and a running display — on a true headless server use `…_ACTION=file`.

## Why a `.desktop` file?

The right-click entry is not a program — it is a small descriptor that tells the
file manager *"show an action called ‘Send via AirDrop’, and run `howly-drop`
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
