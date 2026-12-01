#!/usr/bin/env bash
# Shared non-secret configuration for upload and recovery.

RELEASE_SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# This repository is the ft_ping_machine submodule of ft_ping: the parent's
# scripts/vm/settings.sh holds the release settings, and its
# checksums/disk-image.sha256 the SHA-256 every disk must match.
if [[ -f $RELEASE_SCRIPT_DIR/../scripts/vm/settings.sh ]]; then
	FT_PING_ROOT=$(cd -- "$RELEASE_SCRIPT_DIR/.." && pwd)
	# shellcheck source=/dev/null
	source "$FT_PING_ROOT/scripts/vm/settings.sh"
	RELEASE_IMAGE_DEFAULT="$FT_PING_ROOT/images/ft_ping.qcow2"
	RELEASE_CHECKSUM="$FT_PING_ROOT/checksums/disk-image.sha256"
else
	# This repository can also be cloned and used by itself.
	RELEASE_IMAGE_DEFAULT="$RELEASE_SCRIPT_DIR/downloads/ft_ping.qcow2"
	RELEASE_CHECKSUM=
fi

: "${RELEASE_REPOSITORY:=Rodolfo9898/ft_ping_machine}"
: "${RELEASE_TAG:=ft_ping-final}"
: "${RELEASE_IMAGE:=$RELEASE_IMAGE_DEFAULT}"
: "${RELEASE_DOWNLOAD_DIR:=$RELEASE_SCRIPT_DIR/downloads}"

# One file: a zstd-compressed qcow2, far below GitHub's 2 GiB asset limit.
IMAGE_NAME=ft_ping.qcow2

die() { printf 'error: %s\n' "$*" >&2; exit 1; }

need() {
	local command
	for command in "$@"; do
		command -v "$command" > /dev/null 2>&1 || die "required command not found: $command"
	done
}

# Prints the SHA-256 from the parent's checksums/disk-image.sha256, or nothing
# when there is none.
submitted_sha256() {
	[[ -n $RELEASE_CHECKSUM && -f $RELEASE_CHECKSUM ]] || return 0
	awk 'NR == 1 && length($1) == 64 && $1 ~ /^[0-9a-f]+$/ { print $1 }' "$RELEASE_CHECKSUM"
}
