import subprocess
import urllib.parse
import gi
gi.require_version('Nautilus', '3.0')
from gi.repository import Nautilus, GObject


class OpenTerminator(GObject.GObject, Nautilus.MenuProvider):
    def get_background_items(self, window, current_folder):
        item = Nautilus.MenuItem(
            name='OpenTerminator::open',
            label='Open Terminator Here',
            tip='Open Terminator in this folder'
        )
        item.connect('activate', self._open, current_folder)
        return [item]

    def _open(self, menu, folder):
        path = urllib.parse.unquote(folder.get_uri()[7:])  # strip file://
        subprocess.Popen(['terminator', '--working-directory', path])
