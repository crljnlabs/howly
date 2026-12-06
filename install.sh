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
LIB="$HOME/.local/lib/howly"                # the share window (Python + QML)
ICONS="$HOME/.local/share/icons/hicolor"
UNITS="$HOME/.config/systemd/user"
KSMENU="$HOME/.local/share/kio/servicemenus"
GSCRIPTS="$HOME/.local/share/nautilus/scripts"
APPS="$HOME/.local/share/applications"
GSCRIPT_NAME="Send to nearby device (howly)"
SERVICE=howly.service

CONFDIR="$HOME/.config/howly"

if [[ "${1:-}" == "uninstall" ]]; then
  systemctl --user disable --now "$SERVICE" 2>/dev/null || true
  rm -f "$BIN/howly" "$BIN/howly-drop" "$BIN/howly-receive" "$BIN/howly-share" \
        "$UNITS/$SERVICE" "$KSMENU/howly-send.desktop" "$GSCRIPTS/$GSCRIPT_NAME" \
        "$CONFDIR/howly.conf" \
        "$ICONS/scalable/apps/howly.svg" "$ICONS/symbolic/apps/howly-symbolic.svg" \
        "$APPS/howly.desktop"
  rm -rf "$LIB"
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
# Share window: script + QML side by side, launched via a symlink in BIN.
install -Dm755 "$SRC/howly-share"     "$LIB/howly-share"
install -Dm644 "$SRC/howly-share.qml" "$LIB/howly-share.qml"
install -Dm644 "$SRC/howly-owl.svg"    "$LIB/howly-owl.svg"
install -Dm755 "$SRC/howly-progress"   "$LIB/howly-progress"
install -Dm755 "$SRC/howly-setup"      "$LIB/howly-setup"
ln -sf "$LIB/howly-share" "$BIN/howly-share"
python3 -c 'import PySide6.QtQuick' 2>/dev/null || \
  echo "note: PySide6 not found (pacman -S pyside6). The right-click menu falls back to plain dialogs."
# App icon (notifications, share window, menu entry).
install -Dm644 "$SRC/icons/howly.svg"          "$ICONS/scalable/apps/howly.svg"
install -Dm644 "$SRC/icons/howly-symbolic.svg" "$ICONS/symbolic/apps/howly-symbolic.svg"
touch "$ICONS" 2>/dev/null || true
# Hidden app entry: lets notifications show howly's name and icon.
mkdir -p "$APPS"
# Icon as a path: Plasma's notification header doesn't always find the name.
sed -e "s|^Exec=howly-drop |Exec=$BIN/howly-drop |" \
    -e "s|^Icon=howly\$|Icon=$ICONS/scalable/apps/howly.svg|" "$SRC/howly.desktop" > "$APPS/howly.desktop"
command -v update-desktop-database >/dev/null && update-desktop-database "$APPS" 2>/dev/null || true
command -v kbuildsycoca6 >/dev/null && kbuildsycoca6 >/dev/null 2>&1 || true   # KDE's app cache
# Sample config (don't clobber an existing one).
[[ -f "$CONFDIR/howly.conf" ]] || install -m 644 "$SRC/howly.conf" "$CONFDIR/howly.conf"
# Point the user service at the per-user binary path.
sed -e "s|^ExecStart=.*|ExecStart=$BIN/howly-receive|" \
    -e "s|^ExecStop=.*|ExecStop=$BIN/howly-receive --stop|" "$SRC/howly.service" > "$UNITS/$SERVICE"
systemctl --user daemon-reload
systemctl --user enable "$SERVICE"
systemctl --user restart "$SERVICE"   # restart so an update takes effect
echo "core installed; receiver running."

if [[ "$WANT_KDE" != no ]] && \
   { command -v dolphin >/dev/null || [[ "${XDG_CURRENT_DESKTOP:-}" == *KDE* ]]; }; then
  mkdir -p "$KSMENU"
  # Absolute path: Dolphin is started by Plasma with the session PATH, which
  # usually lacks ~/.local/bin, so a bare "howly-drop" can't be run from the
  # menu (and KIO may hide an entry whose program it can't find at all).
  sed "s|^Exec=howly-drop |Exec=$BIN/howly-drop |" "$SRC/kde/howly-send.desktop" \
    > "$KSMENU/howly-send.desktop"
  chmod 755 "$KSMENU/howly-send.desktop"
  echo "KDE: Dolphin right-click installed (restart Dolphin to see it)."
fi

if [[ "$WANT_GNOME" != no ]] && \
   { command -v nautilus >/dev/null || [[ "${XDG_CURRENT_DESKTOP:-}" == *GNOME* ]]; }; then
  mkdir -p "$GSCRIPTS"
  # Same PATH caveat as for Dolphin: point the script at the absolute binary.
  sed "s|^exec howly-drop |exec $BIN/howly-drop |" "$SRC/gnome/nautilus-script" \
    > "$GSCRIPTS/$GSCRIPT_NAME"
  chmod 755 "$GSCRIPTS/$GSCRIPT_NAME"
  echo "GNOME: Nautilus script installed (right-click -> Scripts)."
fi

echo
echo "Send:     howly-drop file.png        (or -r to resend to the last device)"
echo "Receive:  runs in the background -> ~/Downloads"
case ":$PATH:" in
  *":$BIN:"*) : ;;
  *) echo "NOTE: add to ~/.bashrc:  export PATH=\"$BIN:\$PATH\"" ;;
esac
