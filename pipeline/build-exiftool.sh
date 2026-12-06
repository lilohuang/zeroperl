#!/bin/sh
set -e

EXIFTOOL_VERSION="${EXIFTOOL_VERSION:-13.65}"
NATIVE_DIR="${NATIVE_DIR:-/build/native}"
REPO_DIR="${REPO_DIR:-/build/repo}"
EXIFTOOL_ARCHIVE_URL="${EXIFTOOL_ARCHIVE_URL:-https://github.com/exiftool/exiftool/archive/refs/tags/${EXIFTOOL_VERSION}.tar.gz}"

export PATH="$NATIVE_DIR/prefix/bin:$PATH"
PERL="$NATIVE_DIR/prefix/bin/perl"

ARCHIVE_FILE="$(mktemp)"
trap 'rm -f "$ARCHIVE_FILE"' EXIT

curl -fsSL "$EXIFTOOL_ARCHIVE_URL" -o "$ARCHIVE_FILE"
tar -xzf "$ARCHIVE_FILE" -C /build
cd "/build/exiftool-${EXIFTOOL_VERSION}"
$PERL Makefile.PL
make
make install PREFIX="$NATIVE_DIR/prefix"

INSTALLED_VERSION="$("$NATIVE_DIR/prefix/bin/exiftool" -ver)"
if [ "$INSTALLED_VERSION" != "$EXIFTOOL_VERSION" ]; then
    echo "Expected ExifTool $EXIFTOOL_VERSION, installed $INSTALLED_VERSION" >&2
    exit 1
fi

cd "$REPO_DIR"
sed -i "/\$SIG{INT}\\s*=\\s*'SigInt';/d" "$NATIVE_DIR/prefix/bin/exiftool"
sed -i "/\$SIG{CONT}\\s*=\\s*'SigCont';/d" "$NATIVE_DIR/prefix/bin/exiftool"
perltidy --delete-block-comments --delete-side-comments --delete-pod \
    "$NATIVE_DIR/prefix/bin/exiftool" -o "$REPO_DIR/exiftool.min.pl"
