"""Give the swipe-home hint the same screen transform as the page stack."""
from pathlib import Path
import sys

window = Path(sys.argv[1]) / 'usr/lib/qt5/qml/Sailfish/Silica/ApplicationWindow.qml'
qml = window.read_text()
# ReturnToHomeHint applies page rotation relative to a portrait canvas.
# wallpaper compensates for the native screen orientation and hosts the pages at z=1.
original = '    PrivatePath.ReturnToHomeHintCounter {}'
adjusted = '''    PrivatePath.ReturnToHomeHintCounter {
        parent: wallpaper
        z: 2
    }'''
if adjusted not in qml:
    if qml.count(original) != 1 or 'id: wallpaper' not in qml:
        raise SystemExit('Unexpected Silica ApplicationWindow layout')
    window.write_text(qml.replace(original, adjusted))

# Loader sizes its direct child to the canvas. Let the hint swap its own axes.
counter = window.parent / 'private/ReturnToHomeHintCounter.qml'
qml = counter.read_text()
original = '    source: "ReturnToHomeHint.qml"'
adjusted = '''    sourceComponent: Item {
        ReturnToHomeHint {}
    }'''
if adjusted not in qml:
    if qml.count(original) != 1:
        raise SystemExit('Unexpected Silica home hint loader')
    counter.write_text(qml.replace(original, adjusted))
