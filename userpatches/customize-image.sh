#!/bin/bash
set -e
BOARD=$3
[ "$BOARD" = mx10-pro-6k ] || exit 0
command -v iw > /dev/null || { apt-get update && apt-get install -y iw; }
for p in linux-image-current-sunxi64 linux-dtb-current-sunxi64; do
	dpkg-query -W "$p" > /dev/null
	apt-mark hold "$p"
done
