#!/usr/bin/env bash
set -euo pipefail

# Build the tray's DBusMenu translator when Fedora packages are unavailable.
commit=6665f7708ef15baa5538f5582b81ceb75a104a24
build_dir="$(mktemp -d)"
trap 'rm -rf "$build_dir"' EXIT

curl -fL --retry 3 "https://github.com/rilian-la-te/vala-panel-appmenu/archive/${commit}.tar.gz" -o "$build_dir/source.tar.gz"
mkdir "$build_dir/source"
tar -xf "$build_dir/source.tar.gz" -C "$build_dir/source" --strip-components=1
meson setup "$build_dir/build" "$build_dir/source/subprojects/appmenu-glib-translator" --prefix=/usr/local --libdir=lib64
meson install -C "$build_dir/build"
ldconfig
