#!/usr/bin/env bash

set -e

cd "$(dirname "$0")"

GODOT_COMMIT=$(jq --raw-output '.godot_commit' ./config.json)
PULL_PATCHES=$(jq --raw-output '.pulls[]' ./config.json)
FILE_PATCHES=$(jq --raw-output '.patches[]' ./config.json)

GODOT_SOURCE_URL="https://github.com/godotengine/godot/archive/${GODOT_COMMIT}.tar.gz"

mkdir -p godot-source
curl -Ls "$GODOT_SOURCE_URL" | tar xz --strip-components=1 -C godot-source

pushd godot-source
  for p in $PULL_PATCHES; do
    curl -L https://github.com/godotengine/godot/pull/$p.diff -o $p.diff
    patch -p1 < $p.diff
  done
  for p in $FILE_PATCHES; do
    patch -p1 < ../$p
  done

  # build the editor too, for automated export stuff in Github CI later
  scons platform=linuxbsd arch=$BUILD_ARCH target=editor production=yes lto=none accesskit=no angle=no debug_symbols=yes

  scons platform=linuxbsd arch=$BUILD_ARCH target=template_release production=yes lto=none accesskit=no angle=no
  scons platform=linuxbsd arch=$BUILD_ARCH target=template_debug   production=yes lto=none accesskit=no angle=no
  strip bin/godot.*
popd # godot-source

mkdir -p build
pushd build
  cp ../godot-source/bin/godot.linuxbsd.editor.$BUILD_ARCH ./

  mkdir -p templates
  cp ../godot-source/bin/godot.linuxbsd.template_release.$BUILD_ARCH ./templates/linux_release.$BUILD_ARCH
  cp ../godot-source/bin/godot.linuxbsd.template_debug.$BUILD_ARCH   ./templates/linux_debug.$BUILD_ARCH
popd # build
