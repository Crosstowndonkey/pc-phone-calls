#!/bin/bash
# Prepares the AUR package for the version in VERSION, from its GitHub release
# (so make the GitHub release first). It builds and tests the package, then
# commits it in ../switchhook-aur. Nothing is published without --push.
#
#   packaging/aur/release.sh           prepare and test
#   packaging/aur/release.sh --push    the same, then publish to the AUR
set -euo pipefail
cd "$(dirname "$0")/../.."
root="$PWD"
version=$(cat VERSION)
aur="$root/../switchhook-aur"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

url="https://github.com/Crosstowndonkey/switchhook/releases/download/v$version"
curl -fsSL -o "$work/switchhook-$version.tar.gz" "$url/switchhook-$version.tar.gz"
sum=$(sha256sum "$work/switchhook-$version.tar.gz" | cut -d' ' -f1)
sed -e "s/^pkgver=.*/pkgver=$version/" -e "s/^sha256sums=.*/sha256sums=('$sum')/" \
    packaging/aur/PKGBUILD > "$work/PKGBUILD"
cp packaging/switchhook.install "$work"
(cd "$work" && PKGDEST="$work/out" SRCDEST="$work" BUILDDIR="$work/build" makepkg --force)
(cd "$work" && makepkg --printsrcinfo > .SRCINFO)

# The AUR only takes a branch called master. Commits use the GitHub no-reply
# address, never a private one.
if [ ! -d "$aur/.git" ]; then
    git init -q -b master "$aur"
    git -C "$aur" remote add origin ssh://aur@aur.archlinux.org/switchhook.git
    git -C "$aur" config user.name Crosstowndonkey
    git -C "$aur" config user.email 103472740+Crosstowndonkey@users.noreply.github.com
fi
cp "$work/PKGBUILD" "$work/.SRCINFO" "$work/switchhook.install" "$aur"
git -C "$aur" add PKGBUILD .SRCINFO switchhook.install
git -C "$aur" diff --cached --quiet || git -C "$aur" commit -q -m "Update to $version"

if [ "${1:-}" = "--push" ]; then
    git -C "$aur" push -u origin master
    echo "Published: https://aur.archlinux.org/packages/switchhook"
else
    echo "Ready in $aur (not published). Publish with: packaging/aur/release.sh --push"
fi
