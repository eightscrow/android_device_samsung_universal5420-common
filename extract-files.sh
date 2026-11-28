#!/bin/bash
#
# Copyright (C) 2018-2020 The LineageOS Project
# Modified for chagalllte.
#
# SPDX-License-Identifier: Apache-2.0
#

set -e

DEVICE_COMMON=universal5420-common
VENDOR=samsung

# Load extractutils and do some sanity checks
MY_DIR="${BASH_SOURCE%/*}"
if [[ ! -d "$MY_DIR" ]]; then MY_DIR="$PWD"; fi

ANDROID_ROOT="${MY_DIR}/../../.."

HELPER="${ANDROID_ROOT}/tools/extract-utils/extract_utils.sh"
if [ ! -f "${HELPER}" ]; then
    echo "Unable to find helper script at ${HELPER}"
    exit 1
fi
source "${HELPER}"

# Default to sanitizing the vendor folder before extraction
CLEAN_VENDOR=true

KANG=
SECTION=

while [ "${#}" -gt 0 ]; do
    case "${1}" in
        -n | --no-cleanup )
                CLEAN_VENDOR=false
                ;;
        -k | --kang )
                KANG="--kang"
                ;;
        -s | --section )
                SECTION="${2}"; shift
                CLEAN_VENDOR=false
                ;;
        * )
                SRC="${1}"
                ;;
    esac
    shift
done

if [ -z "${SRC}" ]; then
    SRC="adb"
fi

# Initialize the helper
setup_vendor "${DEVICE_COMMON}" "${VENDOR}" "${ANDROID_ROOT}" true "${CLEAN_VENDOR}"

extract "${MY_DIR}/proprietary-files.txt" "${SRC}" "${KANG}" --section "${SECTION}"

# Fix proprietary blobs
BLOB_ROOT="$ANDROID_ROOT"/vendor/"$VENDOR"/"$DEVICE_COMMON"/proprietary

# Remove troublesome symbol from mali lib

# Update trustlets location
sed -i 's|system/app|vendor/app|g' $BLOB_ROOT/vendor/bin/mcDriverDaemon

# Replace protobuf with vndk29 compat libs for specified libs
"${PATCHELF}" --replace-needed libprotobuf-cpp-lite.so libprotobuf-cpp-lite-v29.so $BLOB_ROOT/vendor/lib/libMcClient.so

# The vendor linker namespace has no libstdc++, and the vendor libui and
# libbinder are not same-process HAL libraries. These blobs import no
# symbol from any of them. patchelf 0.9 edits them, because newer
# versions can leave the PHDR outside every LOAD segment.
"$ANDROID_ROOT"/prebuilts/extract-tools/linux-x86/bin/patchelf-0_9 --remove-needed libstdc++.so --remove-needed libui.so --remove-needed libbinder.so $BLOB_ROOT/vendor/lib/egl/libGLES_mali.so
"$ANDROID_ROOT"/prebuilts/extract-tools/linux-x86/bin/patchelf-0_9 --remove-needed libstdc++.so $BLOB_ROOT/vendor/lib/soundfx/liblvverx.so
"$ANDROID_ROOT"/prebuilts/extract-tools/linux-x86/bin/patchelf-0_9 --remove-needed libstdc++.so $BLOB_ROOT/vendor/lib/soundfx/liblvvetx.so

"${MY_DIR}/setup-makefiles.sh"
