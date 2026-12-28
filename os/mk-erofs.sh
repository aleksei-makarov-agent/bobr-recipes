#!/bin/bash
# Pack a materialized fs-tree into a reproducible EROFS image.
#
# AGENTS: An fs-file hash identifies bytes and metadata, not a physical
# inode. Stream the manifest and materialized data together so that splitting
# a hard link in the store cannot change the image.
set -euo pipefail

tree="${BOBR_INPUTS_DIR:?BOBR_INPUTS_DIR is required}/_tree"
image="${BOBR_OUT_DIR:?BOBR_OUT_DIR is required}/erofs-rootfs.erofs"
seed="${BOBR_BUILD_SEED:?BOBR_BUILD_SEED is required}"

if [[ ! "${seed}" =~ ^[0-9a-fA-F]{32} ]]; then
  echo "mk-erofs: BOBR_BUILD_SEED is not a 32+ hex string: ${seed}" >&2
  exit 1
fi

# First 32 hex chars = 128 bits for the UUID.
h="${seed:0:32}"

# Format as an RFC 9562 version-8 (custom) UUID: force the version nibble (hex
# 13) to 8, and the variant nibble (hex 17) to 10xx (8..b), keeping the rest of
# the seed entropy.
variant_out=$(printf '%x' "$(( 8 + (0x${h:16:1} & 3) ))")
uuid="${h:0:8}-${h:8:4}-8${h:13:3}-${variant_out}${h:17:3}-${h:20:12}"

label="bobr-rootfs"

python3 "$BOBR_INPUTS_DIR/tar_script" "$BOBR_INPUTS_DIR/manifest" "$tree" |
  mkfs.erofs --tar=f --sort=path -T "$SOURCE_DATE_EPOCH" -U "$uuid" -L "$label" "$image"
