"""Keep the Sailfish browser window from covering WebRender with opaque black."""
from pathlib import Path
import sys

window = Path(sys.argv[1]) / 'usr/share/sailfish-browser/shared/BrowserWindow.qml'
qml = window.read_text()
opaque = '    _opaque: false\n'
transparent = '    _backgroundColor: "transparent"\n'

if qml.count(opaque) != 1:
    raise SystemExit('Unexpected BrowserWindow opacity configuration')
if transparent in qml:
    raise SystemExit(0)
if '_backgroundColor:' in qml:
    raise SystemExit('Unexpected BrowserWindow background configuration')

window.write_text(qml.replace(opaque, opaque + transparent))
