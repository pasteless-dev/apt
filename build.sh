#!/bin/sh
# Build the signed apt repository (ADR 0034 of the pasteless repository).
#
# Usage: build.sh SITE KEY
#
# SITE is a new directory. KEY is the fingerprint of the signing key. gpg must
# hold the secret key. The script takes the .deb files of all the releases of
# pasteless-dev/pasteless, and it checks each file against SHA256SUMS.
set -eu

site=${1:?usage: build.sh SITE KEY}
key=${2:?usage: build.sh SITE KEY}
repo=pasteless-dev/pasteless

mkdir "$site"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

for tag in $(gh release list -R "$repo" --limit 100 --json tagName --jq '.[].tagName'); do
	mkdir "$tmp/$tag"
	gh release download "$tag" -R "$repo" -D "$tmp/$tag"
	(cd "$tmp/$tag" && sha256sum -c SHA256SUMS)
	cp "$tmp/$tag"/*.deb "$site/"
done
ls "$site"/*.deb >/dev/null # at least one release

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
