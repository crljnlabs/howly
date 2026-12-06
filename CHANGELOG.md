# Changelog

## Unreleased

- `howly setup`: a guided setup for the Wi-Fi card. It lists the cards, recommends
  one, lets you pick, gives a USB stick a fixed name so it survives other ports
  and reboots, and checks the result with plain advice when something doesn't fit.
- When the radio can't start, howly says why in one notification and keeps
  trying calmly, instead of restarting silently every few seconds.
- Receiving keeps working after the computer sleeps: on wake howly sets the
  radio up afresh (the USB Wi-Fi card is reset while asleep).
- Stopping or restarting howly lets owly sign off first, so nearby devices
  shouldn't list this computer twice anymore.
- Receiving in Plasma shows a real progress bar with speed and file count
  ("2 of 3"), the same view Dolphin uses for copies. Other desktops keep the
  percentage in the notification.
- With several files, the notification now names the file being received.
- Several transfers at once, from one or more devices, each get their own
  progress display and their own "Received" or "failed" notification with the
  right sender.

## 0.1.0 (2026-12-05)

The first release.

### Sending
- Right-click a file in Dolphin (KDE) or Nautilus (GNOME) and choose
  **Send to nearby device**. A small window lists nearby iPhones, iPads and Macs
  as they answer; one click sends.
- The tile you sent to turns into the howly owl, whose eyes follow the progress
  ring until the file has arrived. Clear states for "No answer", "Declined" and
  failures.
- **Send in another format** from the share window: pictures as JPEG, PNG, HEIC,
  WebP or AVIF; notes as Markdown, text or PDF; links and web pages as PDF;
  videos as MP4, MP4 720p or just their sound. Only formats your system can
  convert are offered, with a progress display while converting.
- Previews for pictures, videos and PDFs.
- `howly-drop` on the command line: live device list while searching, pick with
  arrow keys and Enter, progress bar, `-r` resends to the last device,
  `--clipboard` sends what you copied.

### Receiving
- A background service (`howly.service`) keeps this computer visible and puts
  incoming files into `~/Downloads`.
- One notification per transfer: progress while receiving, then a photo preview
  with **Open** and **Show folder**. Readable messages when a transfer fails.
- Links get **Open** and **Copy**. Text and pictures can go straight to the
  clipboard, with a **Save** button to keep the file after all.
- Accept policy: accept everything, ask each time, or only known devices.

### Everyday
- `howly` command: `send`, `list`, `name`, `reload`, `status`, `log`, `trust`.
- `howly name "My Linux"` sets the name other devices see.
- Recently used devices are listed first.
- Light and dark theme, following your desktop.
- Packages for the AUR: `howly`, `howly-kde`, `howly-gnome`.
