#!/usr/bin/env bash
set -e

## SPDX-FileCopyrightText: 2017 Lovell Fuller and others
## SPDX-License-Identifier: Apache-2.0

# Dependency version numbers
source ./versions.properties

VERSION_VIPS_SHORT=${VERSION_VIPS%.[[:digit:]]*}

case ${PLATFORM} in
  *arm64v8)
    ARCH=arm64
    MXE_TARGET=aarch64
    ;;
  *x64)
    ARCH=x64
    MXE_TARGET=x86_64
    ;;
esac

if [ ! -d "build-win64-mxe" ]; then
  git clone https://github.com/libvips/build-win64-mxe.git
fi

echo "Building libvips ${VERSION_VIPS} for ${MXE_TARGET}"
cd build-win64-mxe
git fetch
git checkout -B promote-libjxl origin/promote-libjxl
git pull --ff-only
./build.sh vips-web --target $MXE_TARGET-w64-mingw32.static --ref v${VERSION_VIPS}

echo "Creating tarball"
COMMIT_SHA=$(git ls-remote --heads --tags --refs https://github.com/libvips/libvips.git v${VERSION_VIPS} | cut -c1-7)
mkdir -p "output"
unzip -oq "packaging/vips-dev-${ARCH}-web-${COMMIT_SHA}-static.zip" -d "output"
cd "output/vips-dev-${COMMIT_SHA}"
rm bin/libvips-cpp-42.dll
cp bin/*.dll lib/
cp ../../../THIRD-PARTY-NOTICES.md .
sed -i "s/${COMMIT_SHA}/${VERSION_VIPS}/g" versions.json
tar czf "../../../sharp-libvips-${PLATFORM}.tar.gz" \
  include \
  lib/glib-2.0 \
  lib/libvips.lib \
  lib/*.dll \
  *.json \
  THIRD-PARTY-NOTICES.md
