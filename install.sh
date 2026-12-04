#!/usr/bin/env bash
# Per-user install (no root, no pacman). For packaged installs use the AUR
# packages (howly, howly-kde, howly-gnome) built from packaging/aur/PKGBUILD.
#
#   ./install.sh              install core + auto-detected file-manager menus
#   ./install.sh --no-kde     skip the Dolphin menu
#   ./install.sh --no-gnome   skip the Nautilus script
#   ./install.sh uninstall    remove everything
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; SRC="$HERE/src"

BIN="$HOME/.local/bin"
UNITS="$HOME/.config/systemd/user"
KSMENU="$HOME/.local/share/kio/servicemenus"
GSCRIPTS="$HOME/.local/share/nautilus/scripts"
GSCRIPT_NAME="Send via AirDrop (howly)"
SERVICE=howly.service

CONFDIR="$HOME/.config/howly"

if [[ "${1:-}" == "uninstall" ]]; then
  systemctl --user disable --now "$SERVICE" 2>/dev/null || true
  rm -f "$BIN/howly" "$BIN/howly-drop" "$BIN/howly-receive" "$UNITS/$SERVICE" \
        "$KSMENU/howly-send.desktop" "$GSCRIPTS/$GSCRIPT_NAME" \
        "$CONFDIR/howly.conf"
  rmdir "$CONFDIR" 2>/dev/null || true
  systemctl --user daemon-reload || true
  echo "howly removed."
  exit 0
fi

WANT_KDE=auto; WANT_GNOME=auto
for a in "$@"; do
  case "$a" in --no-kde) WANT_KDE=no;; --no-gnome) WANT_GNOME=no;; esac
done

command -v owly >/dev/null || { echo "owly not found. Install it first (e.g. yay -S owly)."; exit 1; }

mkdir -p "$BIN" "$UNITS" "$CONFDIR"
install -m 755 "$SRC/howly"         "$BIN/howly"
install -m 755 "$SRC/howly-drop"    "$BIN/howly-drop"
install -m 755 "$SRC/howly-receive" "$BIN/howly-receive"
# Sample config (don't clobber an existing one).
[[ -f "$CONFDIR/howly.conf" ]] || install -m 644 "$SRC/howly.conf" "$CONFDIR/howly.conf"
# Point the user service at the per-user binary path.
sed "s|^ExecStart=.*|ExecStart=$BIN/howly-receive|" "$SRC/howly.service" > "$UNITS/$SERVICE"
systemctl --user daemon-reload
systemctl --user enable --now "$SERVICE"
echo "core installed; receiver running."

if [[ "$WANT_KDE" != no ]] && \
   { command -v dolphin >/dev/null || [[ "${XDG_CURRENT_DESKTOP:-}" == *KDE* ]]; }; then
  mkdir -p "$KSMENU"
  install -m 755 "$SRC/kde/howly-send.desktop" "$KSMENU/howly-send.desktop"
  echo "KDE: Dolphin right-click installed."
fi

if [[ "$WANT_GNOME" != no ]] && \
   { command -v nautilus >/dev/null || [[ "${XDG_CURRENT_DESKTOP:-}" == *GNOME* ]]; }; then
  mkdir -p "$GSCRIPTS"
  install -m 755 "$SRC/gnome/nautilus-script" "$GSCRIPTS/$GSCRIPT_NAME"
  echo "GNOME: Nautilus script installed (right-click -> Scripts)."
fi

echo
echo "Send:     howly-drop file.png        (or -r to resend to the last device)"
echo "Receive:  runs in the background -> ~/Downloads"
case ":$PATH:" in
  *":$BIN:"*) : ;;
  *) echo "NOTE: add to ~/.bashrc:  export PATH=\"$BIN:\$PATH\"" ;;
esac
