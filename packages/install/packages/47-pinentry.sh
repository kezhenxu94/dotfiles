#!/usr/bin/env bash

pkg_name="pinentry"
pkg_version="${PINENTRY_VERSION:-1.1.1.1}"

install_pinentry() {
  # Only install on macOS
  if [[ "$os" != "darwin" ]]; then
    return 0
  fi

  local app_bin="$USR_HOME/libexec/pinentry-mac.app/Contents/MacOS/pinentry-mac"

  if [[ -x "$app_bin" ]] && grep -qF "$app_bin" "$USR_HOME/bin/pinentry" 2>/dev/null; then
    return 0
  fi

  # Fall back to building from source (macOS)
  echo "Installing pinentry-mac ${pkg_version}..."

  local src_dir="$USR_HOME/src/pinentry-${pkg_version}"

  download_extract \
    "https://github.com/GPGTools/pinentry/archive/refs/tags/v${pkg_version}.tar.gz" \
    "$USR_HOME/src" || return 1

  cd "$src_dir" || return 1

  autoreconf -fiv &&
    autoconf &&
    ./configure --disable-ncurses --enable-maintainer-mode --prefix="$USR_HOME" \
      CFLAGS="-I$USR_HOME/include -I$USR_HOME/include/ncurses" \
      LDFLAGS="-L$USR_HOME/include -L$USR_HOME/include/ncurses -L$USR_HOME/lib" &&
    make &&
    make install || return 1

  # `make install` does not install the app bundle and leaves bin/pinentry dangling;
  # gpg is built with bin/pinentry as its default pinentry, so point it at the app.
  # A wrapper, not a symlink: launched via a symlink, the app hangs.
  mkdir -p "$USR_HOME/libexec" &&
    rm -rf "$USR_HOME/libexec/pinentry-mac.app" "$USR_HOME/bin/pinentry" &&
    cp -R macosx/pinentry-mac.app "$USR_HOME/libexec/" &&
    printf '#!/bin/sh\nexec "%s" "$@"\n' "$app_bin" >"$USR_HOME/bin/pinentry" &&
    chmod +x "$USR_HOME/bin/pinentry"
}

install_pinentry
