<div align="center">

<img src="src/icons/howly.svg" width="112" alt="howly logo: an owl whose beak is a send arrow">

# howly

**Send files between Linux and your iPhone, iPad or Mac. Right-click, pick a device, done.**

[![AUR](https://img.shields.io/aur/version/howly?label=AUR&color=5D5BC0)](https://aur.archlinux.org/pkgbase/howly)
[![License: MIT](https://img.shields.io/badge/license-MIT-34327E)](LICENSE)
![Linux](https://img.shields.io/badge/platform-Linux-17163A)
![KDE Plasma 6 · GNOME](https://img.shields.io/badge/desktop-KDE%20Plasma%206%20%C2%B7%20GNOME-17163A)
[![owly](https://img.shields.io/badge/built%20on-owly%200.5-F5B83D)](https://github.com/t4t5/owly)
[![GitHub stars](https://img.shields.io/github/stars/crljnlabs/howly?style=flat&color=5D5BC0)](https://github.com/crljnlabs/howly/stargazers)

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

<sub><b>Coming to the AUR very soon.</b> Until the packages are up, <a href="#arch-linux-aur">build them from this repo</a> in two commands.</sub>

</div>

<br>

howly brings the "share with a nearby device" experience to the Linux desktop. It
works with iPhones, iPads and Macs whose sharing is set to **Everyone for 10
Minutes**, with no app on the iPhone and no cloud in between: files go straight
over Wi-Fi.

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
  another one: pictures as JPEG, HEIC, WebP or AVIF, notes and web pages as PDF,
  videos as MP4 or just their sound. howly only offers what your system can
  convert ([details](#send-in-another-format)).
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

> [!IMPORTANT]
> howly needs a Wi-Fi card that owly supports. Not every card can do it: check
> owly's list before you start.

- **[owly](https://github.com/t4t5/owly) ≥ 0.5.0**, pointed at a **Wi-Fi card that
  owly supports**: it needs active monitor mode, ideally on 5 GHz. Run
  `owly doctor`; it should end with `ready`.
- A **systemd** user session and a notification daemon (any desktop).
- For the share window: **PySide6** (`pyside6`).

Tested on Arch Linux with KDE Plasma 6 and a MediaTek MT7612U USB adapter
(`mt76x2u`). The GNOME menu is included but not tested yet.

## Install

### Arch Linux (AUR)

> [!NOTE]
> **The AUR packages are on their way.** AUR sign-ups are paused at the moment,
> so `yay -S howly` doesn't find anything yet. They'll be published as soon as
> possible. Until then, build the same packages straight from this repo
> (owly first: `yay -S owly`):
>
> ```bash
> git clone https://github.com/crljnlabs/howly && cd howly/packaging/aur
> makepkg -s && sudo pacman -U howly-0.1.0-1-any.pkg.tar.zst howly-kde-0.1.0-1-any.pkg.tar.zst
> ```

```bash
yay -S howly howly-kde          # KDE / Dolphin
yay -S howly howly-gnome        # GNOME / Nautilus (experimental)
howly setup                     # pick your Wi-Fi card, guided
systemctl --user enable --now howly.service
```

`howly setup` lists your Wi-Fi cards, recommends the one that fits, gives a USB
stick a fixed name (so it keeps working on any port and after every reboot) and
checks the result. If something doesn't fit, it tells you what to do.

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

`./install.sh uninstall` removes it again. owly has to be installed separately;
then run `howly setup`.

## Usage

> [!TIP]
> On the iPhone, set receiving to **Everyone for 10 Minutes** in Control Center,
> and keep it unlocked while sending.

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

Choose with <kbd>↑</kbd> <kbd>↓</kbd>, send with <kbd>Enter</kbd>, cancel with <kbd>q</kbd>:
devices show up while the search is still running.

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
| pictures (PNG, JPEG, SVG, …) | JPEG, PNG | nothing extra |
| | WebP | `qt6-imageformats` |
| | HEIC, AVIF (also to open them) | `kimageformats` with `libheif` / `libavif` |
| notes (`.txt`, `.md`) | Markdown, plain text, PDF, web page | nothing extra |
| | Word (`.docx`) | `pandoc-cli` |
| a link, or an `.html` file | PDF of the page | `qt6-webengine` |
| videos | MP4, a smaller 720p MP4, or the sound only | `ffmpeg` |

Formats your system can't write don't appear in the menu. While a video is
converted, the window shows how far it is; you can already click a device, and
howly sends as soon as the copy is ready. Converted pictures are upright but
leave out the photo's metadata, such as location and camera.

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

> [!WARNING]
> `known` goes by the device **name**, and a name can be faked. It saves you
> prompts, but it doesn't prove who is sending.

## FAQ

<details>
<summary><b>Does it work with “Contacts Only”?</b></summary>

Sending **to** an iPhone set to Contacts Only can't work. Such an iPhone only
answers senders that carry an identity Apple signed for their Apple ID, and a
Linux computer can't get one. Use **Everyone for 10 Minutes**. The setting only
decides who may send *to* the iPhone, so sending from the iPhone to Linux should
still work.
</details>

<details>
<summary><b>Why does the tile say “No answer” although the iPhone still asks?</b></summary>

owly 0.5.0 stops waiting for Accept/Decline after 20 seconds, but the iPhone keeps
asking. Tap Decline on the iPhone and send again.
</details>

<details>
<summary><b>The entry is missing from Dolphin's right-click menu.</b></summary>

Restart Dolphin (`killall dolphin`). If it's still missing, check
*Settings → Configure Dolphin → Context Menu*.
</details>

<details>
<summary><b>An owly update broke howly.</b></summary>

howly is tested with owly **0.5.0** and notes in its log (`howly log`) when it
finds another version. Until howly catches up, go back to the tested version:

```bash
git clone https://github.com/t4t5/owly && cd owly
git checkout v0.5.0 && makepkg -si
```
</details>

## How it works

```mermaid
flowchart LR
    menu["Right-click menu<br/>share window"] --> send["owly send"]
    cli["howly-drop"] --> send
    rx["howly receiver<br/>(runs in the background)"] --> recv["owly receive"]
    send --> radio["owly + Wi-Fi card"]
    recv --> radio
    radio <-->|AWDL| apple["iPhone · iPad · Mac"]
    rx --> out["notifications<br/>clipboard · Downloads"]
```

owly speaks Apple's Wi-Fi link (AWDL) and the sharing protocol on top of it. howly
runs owly, reads what it reports, and turns that into windows, notifications and
files.

## Credits

- [**owly**](https://github.com/t4t5/owly) by t4t5 does all the radio and
  protocol work howly builds on.
- The [Secure Mobile Networking Lab (SEEMOO)](https://www.seemoo.tu-darmstadt.de/)
  at TU Darmstadt first took Apple's Wi-Fi link and file sharing apart in public
  research ([OWL](https://github.com/seemoo-lab/owl),
  [OpenDrop](https://github.com/seemoo-lab/opendrop)). Projects like this one
  exist because of that work.

---

<sub>howly is not affiliated with or endorsed by Apple Inc. iPhone, iPad and Mac
are trademarks of Apple Inc., used here only to describe compatibility.</sub>
