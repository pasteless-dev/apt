#!/bin/sh
# Build the signed apt repository.
#
# Usage: build.sh SITE KEY
#
# SITE is a new directory. KEY is the fingerprint of the signing key. gpg must
# hold the secret key. The script takes the .deb files of the newest 10 releases of
# pasteless-dev/pasteless, and it checks each file against SHA256SUMS.
set -eu

site=${1:?usage: build.sh SITE KEY}
key=${2:?usage: build.sh SITE KEY}
repo=pasteless-dev/pasteless

mkdir "$site"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

for tag in $(gh release list -R "$repo" --limit 10 --json tagName --jq '.[].tagName'); do
	mkdir "$tmp/$tag"
	gh release download "$tag" -R "$repo" -D "$tmp/$tag"
	(cd "$tmp/$tag" && sha256sum -c SHA256SUMS)
	cp "$tmp/$tag"/*.deb "$site/"
done
ls "$site"/*.deb >/dev/null # at least one release

# The package pasteless-keyring has the public key. Its version is the date
# when the key expires (the date of its creation if it never expires), so a
# renewed key makes a newer version, and apt upgrade installs it.
stamp=$(gpg --list-keys --with-colons "$key" | awk -F: '/^pub/ {print ($7 != "" ? $7 : $6); exit}')
version=$(date -u -d "@$stamp" +%Y%m%d)
pkg=$tmp/pasteless-keyring
mkdir -p "$pkg/DEBIAN" "$pkg/usr/share/keyrings"
gpg --armor --export "$key" >"$pkg/usr/share/keyrings/pasteless.asc"
chmod 755 "$pkg" "$pkg/DEBIAN" "$pkg/usr" "$pkg/usr/share" "$pkg/usr/share/keyrings"
chmod 644 "$pkg/usr/share/keyrings/pasteless.asc"
cat >"$pkg/DEBIAN/control" <<EOF
Package: pasteless-keyring
Version: $version
Architecture: all
Maintainer: Pasteless <admin@pasteless.dev>
Section: misc
Priority: optional
Description: signing key of the Pasteless apt repository
 The public key that apt uses to check the packages of apt.pasteless.dev.
EOF
dpkg-deb --root-owner-group --build "$pkg" "$site/pasteless-keyring_${version}_all.deb"

cp "$(dirname "$0")/index.html" "$site/"
cd "$site"
apt-ftparchive packages . >Packages
apt-ftparchive \
	-o APT::FTPArchive::Release::Origin=Pasteless \
	-o APT::FTPArchive::Release::Label=Pasteless \
	-o APT::FTPArchive::Release::Architectures="amd64 arm64" \
	release . >Release
gpg --batch --yes --local-user "$key" --clearsign -o InRelease Release
gpg --batch --yes --local-user "$key" --armor --detach-sign -o Release.gpg Release
gpg --armor --export "$key" >pasteless.asc
