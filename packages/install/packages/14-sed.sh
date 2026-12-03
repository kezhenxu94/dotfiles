#!/usr/bin/env bash

pkg_name="sed"
pkg_version="${SED_VERSION:-4.10}"

install_sed() {
  # macOS ships BSD sed, so check for GNU sed specifically
  if sed --version 2>/dev/null | grep -q GNU; then
    return 0
  fi

  if try_package_manager sed; then
    return 0
  fi

  install_gnu_tool "$pkg_name" "$pkg_version" \
    "https://ftp.gnu.org/gnu/sed/sed-${pkg_version}.tar.xz"
}

install_sed
