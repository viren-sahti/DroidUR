#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUTPUT="${1:-$ROOT/site}"
TOOL="${TERMUX_APT_REPO:-termux-apt-repo}"

if [[ "$OUTPUT" != /* ]]; then
    OUTPUT="$ROOT/$OUTPUT"
fi

if [[ "$OUTPUT" == "/" || "$OUTPUT" == "$ROOT" ]]; then
    printf '%s\n' "Invalid output directory."
    exit 1
fi

rm -rf "$OUTPUT"
mkdir -p "$OUTPUT"

cp "$ROOT/index.html" "$OUTPUT/index.html"
cp "$ROOT/droidur-keyring.gpg" "$OUTPUT/droidur-keyring.gpg"

HAS_PACKAGE=0

while IFS= read -r -d '' DEB; do
    HAS_PACKAGE=1

    dpkg-deb --info "$DEB" >/dev/null

    ARCH="$(dpkg-deb -f "$DEB" Architecture)"
    PACKAGE="$(dpkg-deb -f "$DEB" Package)"
    VERSION="$(dpkg-deb -f "$DEB" Version)"

    if [[ "$ARCH" != "aarch64" ]]; then
        printf 'Unsupported architecture in %s: %s\n' "$DEB" "$ARCH"
        exit 1
    fi

    EXPECTED="${PACKAGE}_${VERSION}_${ARCH}.deb"

    if [[ "$(basename "$DEB")" != "$EXPECTED" ]]; then
        printf 'Invalid package filename: %s\nExpected: %s\n' "$(basename "$DEB")" "$EXPECTED"
        exit 1
    fi
done < <(find "$ROOT/packages/main" -maxdepth 1 -type f -name '*.deb' -print0)

if [[ "$HAS_PACKAGE" -eq 0 ]]; then
    command -v "$TOOL" >/dev/null 2>&1 || { printf "%s\n" "termux-apt-repo is not installed."; exit 1; }
    "$TOOL" "$ROOT/packages" "$OUTPUT" termux main --sign
    exit 0
    printf '%s\n' "No packages found. Publishing the repository landing page."
    exit 0
fi

command -v "$TOOL" >/dev/null 2>&1 || {
    printf '%s\n' "termux-apt-repo is not installed."
    exit 1
}

"$TOOL" "$ROOT/packages" "$OUTPUT" termux main --sign

printf '%s\n' "DroidUR repository successfully generated."
