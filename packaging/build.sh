#!/bin/bash
# Builds the downloadable files for a GitHub release into dist/:
#   the Arch / Manjaro package, a source tarball (with install.sh) and SHA256SUMS.
# The tarball is made from the last commit, so commit before building.
set -euo pipefail
cd "$(dirname "$0")/.."
root="$PWD"
version=$(cat VERSION)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p dist
rm -f dist/*

cp phone 50-phone-calls.conf phone-clean-mic.conf README.md LICENSE packaging/*.desktop \
   packaging/pc-phone-calls.install "$work"
sed "s/@VERSION@/$version/" packaging/PKGBUILD > "$work/PKGBUILD"
(cd "$work" && PKGDEST="$work/out" BUILDDIR="$work/build" PKGEXT=.pkg.tar.zst \
    PACKAGER="Crosstowndonkey" makepkg --nodeps --force >/dev/null)

# makepkg puts a list of everything installed on this PC, and local folder
# paths, into .BUILDINFO. pacman doesn't need it: repack without it.
pkg=$(ls "$work"/out/*.pkg.tar.zst)
mkdir "$work/repack"
bsdtar -xpf "$pkg" -C "$work/repack"
rm "$work/repack/.BUILDINFO" "$work/repack/.MTREE"
(
    cd "$work/repack"
    files=(.PKGINFO .INSTALL etc usr)
    LANG=C bsdtar -czf .MTREE --format=mtree --uid 0 --gid 0 --uname root --gname root \
        --options='!all,use-set,type,uid,gid,mode,time,size,sha256,link' "${files[@]}"
    LANG=C bsdtar --zstd -cf "$root/dist/$(basename "$pkg")" \
        --uid 0 --gid 0 --uname root --gname root .MTREE "${files[@]}"
)

git archive --prefix="pc-phone-calls-$version/" -o "dist/pc-phone-calls-$version.tar.gz" HEAD
(cd dist && sha256sum ./*.pkg.tar.zst ./*.tar.gz | sed 's| \./| |' > SHA256SUMS)
ls -l dist
