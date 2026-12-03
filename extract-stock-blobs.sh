#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: 2026 lunar-seal
# SPDX-License-Identifier: Apache-2.0
#
# Fetch the stock firmware for the Galaxy Tab S6 LTE (SM-T865) or Wi-Fi (SM-T860)
# from Samsung's update servers, unpack its vendor image and run the LineageOS
# extraction scripts on it. Nothing is redistributed: the files go straight from
# Samsung into vendor/samsung/ of your source tree.
#
# The files shared by both models (vendor/samsung/sm8150-common) and those of the
# SM-T865 come from the SM-T865 firmware. For the Wi-Fi model, run the script a
# second time with DEVICE=gts6lwifi: that run takes only the SM-T860's own files
# from the SM-T860 firmware.
#
# Usage:  extract-stock-blobs.sh <lineage source tree> [firmware.zip]
#
#   firmware.zip   an already downloaded firmware package of the model; skips
#                  the download (about 6 GB)
#
# Environment:
#   DEVICE   gts6l (default) or gts6lwifi
#   REGION   CSC region to download for (default DBT)
#   WORKDIR  where to download and unpack (default ./$DEVICE-firmware, ~12 GB).
#            Each run unpacks into a new subdirectory "unpack.XXXXXX"; nothing
#            that already exists is removed.
#   ALLOW_OTHER_FIRMWARE=1
#            continue although the firmware is not the build the file lists
#            were made from (see EXPECTED below); the result is untested
#
# Needs: samloader (samloader-rs), unzip, tar, lz4, simg2img, debugfs
# (e2fsprogs), python3.

set -euo pipefail

die() { echo "error: $*" >&2; exit 1; }

# EXPECTED: vendor build the proprietary file lists were made from
DEVICE=${DEVICE:-gts6l}
case "$DEVICE" in
    gts6l)     MODEL=SM-T865; EXPECTED=T865XXU6DXE1; EXTRACT_ARGS=() ;;
    gts6lwifi) MODEL=SM-T860; EXPECTED=T860XXU5DXJ1; EXTRACT_ARGS=(--only-target) ;;
    *)         die "unknown DEVICE '$DEVICE' (gts6l or gts6lwifi)" ;;
esac
REGION=${REGION:-DBT}
WORKDIR=$(realpath -m "${WORKDIR:-$PWD/$DEVICE-firmware}")

[ $# -ge 1 ] || die "usage: $0 <lineage source tree> [firmware.zip]"
TREE=$(realpath "$1")
ZIP=${2:-}
[ -z "$ZIP" ] || ZIP=$(realpath "$ZIP")
DEVICE_DIR=$TREE/device/samsung/$DEVICE
[ -x "$DEVICE_DIR/extract-files.py" ] || die "$DEVICE_DIR/extract-files.py not found; run 'repo sync' first"

need="unzip tar lz4 simg2img debugfs python3"
[ -n "$ZIP" ] || need="samloader $need"
for tool in $need; do
    command -v "$tool" >/dev/null || die "'$tool' is not installed"
done

mkdir -p "$WORKDIR"
cd "$WORKDIR"

if [ -z "$ZIP" ]; then
    echo ">> Downloading the latest $MODEL firmware for region $REGION from Samsung"
    mkdir -p download
    samloader download --model "$MODEL" --region "$REGION" --out-dir download
    ZIP=$(realpath "$(find download -maxdepth 1 -name "*.zip" -printf "%T@ %p\n" | sort -rn | head -n 1 | cut -d" " -f2-)")
fi
[ -f "$ZIP" ] || die "firmware package $ZIP not found"

echo ">> Unpacking the vendor image from $(basename "$ZIP")"
AP=$(unzip -Z1 "$ZIP" | grep -E '^AP_.*\.tar\.md5$' | head -n 1 || true)
[ -n "$AP" ] || die "no AP_*.tar.md5 in $ZIP"
UNPACK=$(mktemp -d "$WORKDIR/unpack.XXXXXX")
cd "$UNPACK"
# tar stops with an error at the md5 trailer of the archive; the member is complete by then
unzip -p "$ZIP" "$AP" | tar -xf - vendor.img.ext4.lz4 2>/dev/null || true
[ -s vendor.img.ext4.lz4 ] || die "vendor.img.ext4.lz4 not found in $AP"
# lz4 verifies the frame, so a truncated member fails here
lz4 -d -q vendor.img.ext4.lz4 vendor.sparse.img || die "vendor.img.ext4.lz4 is damaged or incomplete"
simg2img vendor.sparse.img vendor.img
rm -f vendor.img.ext4.lz4 vendor.sparse.img

mkdir -p dump/vendor
# debugfs reads the ext4 image without root; it cannot set owners, which is harmless here
debugfs -R "rdump / dump/vendor" vendor.img >/dev/null 2>&1 || true
[ -f dump/vendor/build.prop ] || die "could not unpack the vendor image"
want=$(debugfs -R "ls -l /lib64" vendor.img 2>/dev/null | grep -c '\.so$' || true)
have=$(find dump/vendor/lib64 -maxdepth 1 -name "*.so" | wc -l)
[ "$have" -ge "$want" ] || die "the vendor image was only partly unpacked ($have of $want libraries); is the disk full?"
rm -f vendor.img

FOUND=$(sed -n 's/^ro\.vendor\.build\.version\.incremental=//p' dump/vendor/build.prop)
echo ">> Vendor build: $FOUND"
if [ "$FOUND" != "$EXPECTED" ]; then
    echo "The file lists were made from $EXPECTED and the releases are built from it." >&2
    echo "With $FOUND, files may be missing or differ and the build is not the tested one." >&2
    [ "${ALLOW_OTHER_FIRMWARE:-}" = 1 ] || die "set ALLOW_OTHER_FIRMWARE=1 to extract from $FOUND anyway (unpacked in $UNPACK)"
    echo "warning: continuing with $FOUND as requested" >&2
fi

echo ">> Extracting the proprietary files into $TREE/vendor/samsung"
cd "$DEVICE_DIR"
./extract-files.py "${EXTRACT_ARGS[@]}" "$UNPACK/dump"

echo ">> Done. The unpacked firmware is in $UNPACK and can be deleted."
