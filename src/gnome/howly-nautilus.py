# howly-nautilus.py — Nautilus right-click entry "Send to nearby device (howly)".
#
# EXPERIMENTAL / untested by the author (developed and tested on KDE only).
# Needs python-nautilus (the "nautilus-python" bindings). Installed by the
# howly-gnome package to /usr/share/nautilus-python/extensions/.
#
# The dependency-free alternative is the Nautilus *script* shipped alongside
# this file; see the README.
import subprocess

from gi.repository import GObject, Nautilus


class HowlySendExtension(GObject.GObject, Nautilus.MenuProvider):
    def _send(self, _menu, files):
        paths = []
        for f in files:
            loc = f.get_location()
            if loc and loc.get_path():
                paths.append(loc.get_path())
        if paths:
            subprocess.Popen(["howly-drop", "--gui", *paths])

    def get_file_items(self, *args):
        # Nautilus 4.0 calls get_file_items(files); older calls (window, files).
        files = [f for f in args[-1] if not f.is_directory()]
        if not files:
            return []
        item = Nautilus.MenuItem(
            name="Howly::Send",
            label="Send to nearby device (howly)",
            tip="Send these files to an Apple device",
        )
        item.connect("activate", self._send, files)
        return [item]
