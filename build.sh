#!/bin/bash
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
REF=d2b12f299428263fecc7a938d4f6c5af1fa6cb33
RELEASE=${RELEASE:-trixie}
DESKTOP=${DESKTOP:-no}
if [ ! -d build/.git ]; then
	git init -q build
	git -C build remote add origin https://github.com/armbian/build
fi
git -C build fetch -q --depth 1 origin "$REF"
git -C build checkout -q --force FETCH_HEAD
mkdir -p build/userpatches
cp -r userpatches/. build/userpatches/
args=(BOARD=mx10-pro-6k BRANCH=current "RELEASE=$RELEASE" KERNEL_CONFIGURE=no COMPRESS_OUTPUTIMAGE=sha,xz)
if [ "$DESKTOP" = no ]; then
	args+=(BUILD_DESKTOP=no BUILD_MINIMAL=yes)
else
	args+=(BUILD_DESKTOP=yes BUILD_MINIMAL=no "DESKTOP_ENVIRONMENT=$DESKTOP" DESKTOP_TIER=minimal)
fi
cd build
./compile.sh build "${args[@]}" "$@"
ls -lh output/images
