"""Give the swipe-home hint the same screen transform as the page stack."""
from pathlib import Path
import sys

window = Path(sys.argv[1]) / 'usr/lib/qt5/qml/Sailfish/Silica/ApplicationWindow.qml'
# Keep the vendor files available for a single recovery boot.
stock = Path(sys.argv[1]) / 'usr/share/sailfish-live/stock-hints'
stock.mkdir(parents=True, exist_ok=True)
# Keep the original Loader and its parent. Only the hint's local angle
# needs to include both the native screen and page transforms.
hint = window.parent / 'private/ReturnToHomeHint.qml'
qml = hint.read_text()
original = """    rotation: pageStack.currentOrientation === Orientation.Landscape
              ? 90
              : pageStack.currentOrientation === Orientation.PortraitInverted
                ? 180
                : pageStack.currentOrientation === Orientation.LandscapeInverted
                  ? 270
                  : 0"""
adjusted = '    rotation: (_wallpaperItem.rotation + _rotatingItem.rotation) % 360'
if qml.count(original) + qml.count(adjusted) != 1:
    raise SystemExit('Unexpected Silica home hint rotation')
for alias in ('_wallpaperItem', '_rotatingItem'):
    if f'property alias {alias}:' not in window.read_text():
        raise SystemExit(f'Missing Silica window alias {alias}')
(stock / hint.name).write_text(qml.replace(adjusted, original))
if original in qml:
    hint.write_text(qml.replace(original, adjusted))
