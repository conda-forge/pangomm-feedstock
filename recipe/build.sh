#!/usr/bin/env bash
set -ex

# get meson to find pkg-config when cross compiling
export PKG_CONFIG=$BUILD_PREFIX/bin/pkg-config

meson setup builddir ${MESON_ARGS} \
    --wrap-mode=nofallback \
    -Dbuild-documentation=false

ninja -C builddir -j${CPU_COUNT}
ninja -C builddir test
ninja -C builddir install
