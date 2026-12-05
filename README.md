<div align="center">

<img src="src/icons/howly.svg" width="112" alt="howly logo: an owl whose beak is a send arrow">

# howly

**Send files between Linux and your iPhone, iPad or Mac. Right-click, pick a device, done.**

[![AUR](https://img.shields.io/aur/version/howly?label=AUR&color=5D5BC0)](https://aur.archlinux.org/pkgbase/howly)
[![License: MIT](https://img.shields.io/badge/license-MIT-34327E)](LICENSE)
![Linux](https://img.shields.io/badge/platform-Linux-17163A)

[Install](#install) · [Features](#features) · [Usage](#usage) · [Configuration](#configuration) · [FAQ](#faq)

<br>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/share-dark.png">
  <img src="docs/screenshots/share-light.png" width="860" alt="The howly share window: nearby devices appear as tiles; while sending, the tile turns into the owl and a ring fills with the progress">
</picture>

<br>

```bash
yay -S howly howly-kde
```

<sub>Arch Linux · KDE. GNOME: <code>howly-gnome</code> · other distros and setup: <a href="#install">Install</a></sub>

</div>

<br>

howly brings the "share with a nearby device" experience to the Linux desktop. It
works with the AirDrop feature of Apple devices set to **Everyone for 10 Minutes**,
with no app on the iPhone and no cloud in between: files go straight over Wi-Fi.

It's built on [**owly**](https://github.com/t4t5/owly), which does the radio and
protocol work. howly adds what makes it feel at home on a desktop: a share window,
a right-click entry, notifications with progress, a receiver that's always on, and
a friendly CLI.

## Features

- **Right-click → Send to nearby device.** In Dolphin (KDE) and Nautilus (GNOME).
  A small window opens, nearby devices appear as they answer, and a click sends.
- **An owl that watches your upload.** The tile you sent to becomes the howly owl;
  its eyes follow the progress ring around once until the file has arrived.
- **Always ready to receive.** A background service puts incoming files into
  `~/Downloads` and shows **one notification per transfer**: progress while
  receiving, then a photo preview with **Open** and **Show folder**.
- **Send it in another format.** Click "PNG image" in the share window and pick
  JPEG, HEIC, WebP or AVIF instead; text goes as Markdown, a web page or a Word
  document. howly only offers what your system can convert
  ([details](#send-in-another-format)).
- **Links and text, too.** Shared links get **Open** / **Copy**. Text and pictures
  can go straight to the **clipboard**, with a **Save** button in case you want
  the file after all.
- **A CLI that doesn't make you wait.** `howly-drop` lists devices *while* it
  searches: pick with ↑/↓ and Enter, watch a progress bar. `howly-drop -r`
  resends to the last device without asking.
- **Remembers your devices.** Devices you recently sent to or received from are
  listed first.
- **Your name, your choice.** `howly name "My Linux"` sets what iPhones show.
- **Light and dark.** The share window follows your desktop theme.

## Requirements

howly is the friendly layer; the hard part is the radio. That has real
requirements:

- **[owly](https://github.com/t4t5/owly) ≥ 0.5.0**, pointed at a **Wi-Fi card that
  owly supports**: it needs active monitor mode, ideally on 5 GHz. Run
  `owly doctor`; it should end with `ready`.
- A **systemd** user session and a notification daemon (any desktop).
- For the share window: **PySide6** (`pyside6`).

Tested on Arch Linux with KDE Plasma 6 and a MediaTek MT7612U USB adapter
(`mt76x2u`). The GNOME menu is included but hasn't been tested by the author yet.
Check owly's README for which Wi-Fi cards work.

## Install

### Arch Linux (AUR)

```bash
yay -S howly howly-kde          # KDE / Dolphin
yay -S howly howly-gnome        # GNOME / Nautilus (experimental)
systemctl --user enable --now howly.service
```

Then point owly at your Wi-Fi card once: set `station = "wlpXXX"` in
`/etc/owly/radio.toml` (your interface name from `iw dev`) and check with
`owly doctor`.

| Package | What it is |
|---|---|
| `howly` | receiver service, `howly-drop` CLI and the share window |
| `howly-kde` | Dolphin right-click menu |
| `howly-gnome` | Nautilus right-click menu (experimental) |

### Any other distro (per user, no root)

```bash
git clone https://github.com/crljnlabs/howly
cd howly && ./install.sh        # core + menus for the file managers it finds
```

`./install.sh uninstall` removes it again. owly has to be installed separately.

## Usage

**On the iPhone:** Control Center → AirDrop → **Everyone for 10 Minutes**, and keep
it unlocked while sending.

### Receive

Nothing to do: once the service runs, other devices see your computer under its
name. Incoming files land in `~/Downloads`.

### Send

Right-click one or more files → **Send to nearby device**. Or from a terminal:

```console
$ howly-drop Sunset.jpg
Send Sunset.jpg (52.9KB) to …
 ❯ 📱 Alex's iPhone
   📱 Alex's iPad
   💻 MacBook Pro

⠼ searching nearby …   ↑↓ choose · Enter send · q cancel
```

```console
 → 📱 Alex's iPhone
 █████████████████░░░░░░░░░░░  61 %  1.2MB / 1.9MB
```

```bash
howly-drop -r photo.png            # resend to the last device, no picker
howly-drop --to "Alex's iPhone" a b
howly-drop --clipboard             # send the clipboard (a URL is sent as a link)
howly-drop --list                  # who's nearby, and recently used devices
```

### Send in another format

In the share window, the line under the file name ("PNG image · 1.2 MB") is a
button: click it and pick a format. howly converts a copy, the original stays as
it is, and the copy is deleted when the window closes.

| From | To | Needs |
|---|---|---|
| pictures (PNG, JPEG, SVG, …; HEIC/AVIF need `kimageformats` to open) | JPEG, PNG | nothing extra |
| | WebP | `qt6-imageformats` |
| | HEIC, AVIF | `kimageformats` with `libheif` / `libavif` |
| `.txt` / `.md` | Markdown / plain text | nothing extra |
| | web page (`.html`), Word (`.docx`) | `pandoc-cli` |

Formats your system can't write don't appear in the menu. Converted pictures
are upright but leave out the photo's metadata, such as location and camera.

### Handy commands

```bash
howly name "My Linux"   # the name nearby devices see (receiving and sending)
howly reload            # apply changes to howly.conf
howly status            # is the receiver running?
howly log               # follow the receiver's log
```

## Configuration

Per user: `~/.config/howly/howly.conf`; system-wide: `/etc/howly/howly.conf`.
Run `howly reload` after editing.

| Key | Default | What it does |
|---|---|---|
| `HOWLY_DIR` | `~/Downloads` | where received files go |
| `HOWLY_NAME` | host name | the name others see (or use `howly name`) |
| `ACCEPT_MODE` | `auto` | `auto`, `ask` or `known` (see [Trust](#who-can-send-me-files)) |
| `TEXT_ACTION` | `ask` | what to do with received text |
| `IMAGE_ACTION` | `file` | what to do with received pictures |

`TEXT_ACTION` and `IMAGE_ACTION` take:

| Value | Behaviour |
|---|---|
| `file` | save the file |
| `clipboard` | copy only; the notification has a **Save** button (the file is kept for a day) |
| `clipboard_and_file` | save it and copy it |
| `ask` | a dialog decides each time |

The clipboard needs `wl-clipboard` (Wayland) or `xclip`/`xsel` (X11).

### Who can send me files?

By default, everyone in range whose device shows yours can send
(`ACCEPT_MODE=auto`). With `ask`, every file waits in a quarantine folder until you
accept it. With `known`, trusted senders go straight through and everyone else is
asked:

```bash
howly trust "Alex's iPhone"     # always accept this device
howly trusted                   # list trusted devices
howly untrust "Alex's iPhone"   # remove it again
```

`known` matches the device **name**, which can be spoofed. It saves you prompts;
it is not a security boundary. Spoof-proof trust needs owly to expose the sender's
key fingerprint, requested upstream in
[t4t5/owly#159](https://github.com/t4t5/owly/issues/159).

## FAQ

<details>
<summary><b>Does it work with “Contacts Only”?</b></summary>

Sending **to** an iPhone set to Contacts Only can't work. Such an iPhone only
answers senders that carry an identity Apple signed for their Apple ID, and a
Linux computer can't get one (owly's `docs/SPEC.md`, §7). Use **Everyone for 10
Minutes**. Sending **from** the iPhone to Linux should not be affected, because that
setting decides who may send *to* the iPhone; this hasn't been verified on a
device yet.
</details>

<details>
<summary><b>Why does the tile say “No answer” although the iPhone still asks?</b></summary>

owly 0.5.0 stops waiting for Accept/Decline after 20 seconds, but the iPhone keeps
asking. Tap Decline on the iPhone and send again.
</details>

<details>
<summary><b>Can the iPhone show the owl instead of a generic icon?</b></summary>

No. A receiver only tells the iPhone a device model, and the iPhone picks one of
its own built-in symbols for it. Pictures are only shown for contacts.
</details>

<details>
<summary><b>The entry is missing from Dolphin's right-click menu.</b></summary>

Restart Dolphin (`killall dolphin`) and check *Settings → Configure Dolphin →
Context Menu*. With the per-user `install.sh`, the entry calls
`~/.local/bin/howly-drop` by its full path, because Dolphin started from Plasma
usually doesn't have `~/.local/bin` on its `PATH`.
</details>

<details>
<summary><b>An owly update broke howly.</b></summary>

howly reads owly's command output and is tested against owly **0.5.0**; the
receiver logs a note when it sees another version (`howly log`). Until howly catches up, you can go back to
the tested version:

```bash
git clone https://github.com/t4t5/owly && cd owly
git checkout v0.5.0 && makepkg -si
```
</details>

## How it works

```
 Dolphin / Nautilus ─┐
 howly-drop (CLI) ───┼─▶ owly send ─┐
                     │              ├─▶ owlyd ─▶ Wi-Fi card (AWDL) ─▶ iPhone · iPad · Mac
 howly.service ──────┴─▶ owly receive ┘
   └─ notifications, clipboard, ~/Downloads
```

owly speaks Apple's Wi-Fi link (AWDL) and the sharing protocol on top of it. howly
runs owly's commands, reads their output, and turns it into windows, notifications
and files. It contains no Apple code.

## Credits

- [owly](https://github.com/t4t5/owly) by t4t5: the AWDL and sharing stack howly
  builds on.
- [OWL](https://github.com/seemoo-lab/owl) and
  [OpenDrop](https://github.com/seemoo-lab/opendrop) by the Secure Mobile
  Networking Lab (SEEMOO), TU Darmstadt: the research that made this possible.

## Legal

howly is **not affiliated with or endorsed by Apple Inc.** AirDrop, iPhone, iPad
and Mac are trademarks of Apple Inc., used here only to describe compatibility.

howly is MIT-licensed ([LICENSE](LICENSE)). owly is MIT; OWL and OpenDrop are
GPLv3. howly only runs `owly` as a separate program.

Maintainers: see [docs/RELEASING.md](docs/RELEASING.md) for publishing to the AUR.
