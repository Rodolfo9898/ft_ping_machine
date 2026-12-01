#!/usr/bin/env bash
# Downloads the disk of the release, and checks it against the release's
# checksum and against the parent's checksums/disk-image.sha256.
set -euo pipefail
. "$(dirname -- "$0")/release-config.sh"

DOWNLOAD_DIR=${1:-$RELEASE_DOWNLOAD_DIR}
OUTPUT=${2:-$RELEASE_IMAGE}
# RELEASE_BASE_URL serves the same files from elsewhere (a mirror, a test).
BASE_URL=${RELEASE_BASE_URL:-"https://github.com/$RELEASE_REPOSITORY/releases/download/$RELEASE_TAG"}

need curl sha256sum
[[ ! -e $OUTPUT ]] || die "refusing to overwrite existing output: $OUTPUT"
mkdir -p "$DOWNLOAD_DIR" "$(dirname -- "$OUTPUT")"

curl --fail --location --retry 5 --output "$DOWNLOAD_DIR/disk-image.sha256" \
	"$BASE_URL/disk-image.sha256"
curl --fail --location --retry 5 --continue-at - \
	--output "$DOWNLOAD_DIR/$IMAGE_NAME.partial" "$BASE_URL/$IMAGE_NAME"

EXPECTED=$(awk 'NR == 1 && length($1) == 64 && $1 ~ /^[0-9a-f]+$/ { print $1 }' "$DOWNLOAD_DIR/disk-image.sha256")
ACTUAL=$(sha256sum -- "$DOWNLOAD_DIR/$IMAGE_NAME.partial" | awk '{ print $1 }')
[[ -n $EXPECTED && $ACTUAL == "$EXPECTED" ]] ||
	die "disk SHA-256 mismatch (release says ${EXPECTED:-none}, got $ACTUAL)"

SUBMITTED=$(submitted_sha256)
if [[ -n $SUBMITTED ]]; then
	[[ $ACTUAL == "$SUBMITTED" ]] ||
		die "downloaded disk SHA-256 $ACTUAL differs from checksums/disk-image.sha256 $SUBMITTED"
	echo "checksums/disk-image.sha256 matches."
fi

mv -- "$DOWNLOAD_DIR/$IMAGE_NAME.partial" "$OUTPUT"
echo "Verified image ready: $OUTPUT"
echo "SHA-256: $ACTUAL"
