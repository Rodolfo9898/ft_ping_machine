#!/usr/bin/env bash
# Publishes the sealed disk and its checksum as a GitHub Release.
set -euo pipefail
. "$(dirname -- "$0")/release-config.sh"

IMAGE=${1:-$RELEASE_IMAGE}
TAG=${2:-$RELEASE_TAG}
ARTIFACT_DIR="$RELEASE_SCRIPT_DIR/artifacts"

need gh sha256sum
[[ -f $IMAGE ]] || die "image not found: $IMAGE"
SHA256=$(sha256sum -- "$IMAGE" | awk '{ print $1 }')
SUBMITTED=$(submitted_sha256)
# Publishing a disk that does not match the submitted checksum would be useless.
[[ -n $SUBMITTED ]] || die "no valid checksums/disk-image.sha256 to compare with (make vm-image)"
[[ $SHA256 == "$SUBMITTED" ]] || die "image SHA-256 $SHA256 differs from checksums/disk-image.sha256 $SUBMITTED"

mkdir -p "$ARTIFACT_DIR"
printf '%s  %s\n' "$SHA256" "$IMAGE_NAME" > "$ARTIFACT_DIR/disk-image.sha256"
ASSETS=("$ARTIFACT_DIR/disk-image.sha256" "$IMAGE#$IMAGE_NAME")

if gh release view "$TAG" --repo "$RELEASE_REPOSITORY" > /dev/null 2>&1; then
	gh release upload "$TAG" "${ASSETS[@]}" --repo "$RELEASE_REPOSITORY" --clobber
else
	gh release create "$TAG" "${ASSETS[@]}" --repo "$RELEASE_REPOSITORY" \
		--title "ft_ping VM disk" \
		--notes "The Debian VM of ft_ping (QEMU, zstd-compressed qcow2): Debian with gcc, make, git, valgrind and inetutils-ping, the project in ~/ft_ping. Use download-image.sh to download and verify it. It holds no clear password: the VM password is given in person."
fi
