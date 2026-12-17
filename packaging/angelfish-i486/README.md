# Angelfish i486 package set

This directory documents the Angelfish runtime package set tested on the Sailfish OS 5.2.0.22 i486 emulator.

The five RPMs are published as assets of the matching GitHub release. The release assets are intended for an existing i486 Sailfish installation and are not part of the base LiveCD build.

## Installation

Download all five RPMs from the release, then install them as root:

    rpm -U --replacepkgs \
      qt-runner-0.4.6-1.9.1.bso.i486.rpm \
      opt-qt5-qtwebengine-5.15.17-1.2406161718.i486.rpm \
      icu70-compat-73.2-2.local.i486.rpm \
      libvpx9-compat-1.14.0-1.local.i486.rpm \
      angelfish-23.04.3+git1-1.3.2.bso.i486.rpm

The Qt and KDE dependencies are provided by the Sailfish Chum i486 repositories. Use the tested HTTP proxy when downloading from the emulator network: `http://192.168.2.209:7890`.

## Sailfish launcher

Install `angelfish-sailfish` as `/usr/local/bin/angelfish-sailfish` and install `org.kde.angelfish.desktop` in `/usr/share/applications/`. The launcher keeps the generic booster path, nested Wayland display, and xdg-shell integration needed for Sailfish desktop switching.

The tested window geometry is 443 by 709 Qt logical pixels. Keyboard Up/Down scrolling works. Vertical touch scrolling remains dependent on the QtWebEngine touch event path in the installed Sailfish Qt runtime.

## Package checksums

`SHA256SUMS` contains the checksums of the release RPM assets.
