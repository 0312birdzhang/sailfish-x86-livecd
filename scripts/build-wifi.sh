#!/bin/bash
set -eu
root=$1
gcc -m32 -idirafter /usr/include/x86_64-linux-gnu -Wall -Wextra -Werror -O2 \
    -nostdlib -pie /usr/lib32/Scrt1.o "$(dirname "$0")/../src/wifi-proxy.c" \
    "$root/usr/lib/libsystemd.so.0" "$root/lib/libc.so.6" -Wl,--allow-shlib-undefined \
    -o "$root/usr/local/bin/sfos-wifi-proxy"
