#!/usr/bin/env bash
set -euo pipefail

src_root="${BOBR_SOURCE_DIR}"

cd "${src_root}/unix"
mkdir -p .tmp
export TMPDIR="${TMPDIR:-$PWD/.tmp}"

./configure --prefix=/usr --mandir=/usr/share/man --disable-rpath

jobs="$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 1)"
# Thread configures ZipFS with the native tclsh. The parallel all target
# otherwise starts configure-packages before the interpreter is ready.
make -j"$jobs" binaries
LD_LIBRARY_PATH="$PWD" make -j"$jobs"

sed -e "s|${src_root}/unix|/usr/lib|" \
    -e "s|${src_root}|/usr/include|" \
    -i tclConfig.sh

version="$(sed -n "s/^TCL_VERSION='\\([^']*\\)'/\\1/p" tclConfig.sh)"
test -n "$version"

for config in pkgs/tdbc[0-9]*/tdbcConfig.sh pkgs/itcl[0-9]*/itclConfig.sh; do
    pkg="${config%/*}"
    # Tcl 9 prefixes shared library names, but not the stub archives.
    libdir="/usr/lib/${pkg#pkgs/}"
    sed -e "s|${src_root}/unix/${pkg}|${libdir}|g" \
        -e "s| -l${pkg#pkgs/}| -ltcl${version%%.*}${pkg#pkgs/}|g" \
        -e "s|${src_root}/${pkg}/generic|/usr/include|g" \
        -e "s|${src_root}/${pkg}/library|${libdir}|g" \
        -e "s|${src_root}/${pkg}|/usr/include|g" \
        -i "$config"
done

mkdir -p "${BOBR_INSTALL_DIR}"
make INSTALL_ROOT="${BOBR_INSTALL_DIR}" install
chmod 644 "${BOBR_INSTALL_DIR}/usr/lib/libtclstub.a"
chmod u+w "${BOBR_INSTALL_DIR}/usr/lib/libtcl${version}.so"
make INSTALL_ROOT="${BOBR_INSTALL_DIR}" install-private-headers
ln -sfv "tclsh${version}" "${BOBR_INSTALL_DIR}/usr/bin/tclsh"
mv "${BOBR_INSTALL_DIR}/usr/share/man/man3/Thread.3" "${BOBR_INSTALL_DIR}/usr/share/man/man3/Tcl_Thread.3"
