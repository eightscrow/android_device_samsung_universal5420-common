/*
 * SPDX-FileCopyrightText: 2026 eightscrow
 * SPDX-License-Identifier: Apache-2.0
 */

/*
 * libsec-ril serves OEM hook requests only to the clients in its
 * allowedProcess table: a row matches the peer's uid (SO_PEERCRED) and the
 * first word of its /proc/<pid>/cmdline. The media row names Android 6's
 * mediaserver, where the audio HAL ran. Here the audio HAL is its own
 * process with the audioserver uid, so libsec-ril closes its connection
 * and the call audio path, call volume and mute never reach the modem.
 *
 * This library is loaded as libsec-ril's first dependency, so its
 * constructor runs after libsec-ril is relocated and before rild starts
 * it. It points the media row at the audio HAL, after checking that the
 * row is the one it expects.
 */

#define LOG_TAG "libshim_secril"

#include <dlfcn.h>
#include <log/log.h>
#include <string.h>

#define AID_MEDIA 1013
#define AID_AUDIOSERVER 1041

struct allowed_process {
    int uid;
    int gid;  // -1: any
    const char* name;
};

static const char audio_hal[] = "/vendor/bin/hw/android.hardware.audio.service";

__attribute__((constructor)) static void admit_audio_hal(void) {
    void* secril = dlopen("libsec-ril.so", RTLD_NOW | RTLD_NOLOAD);
    if (secril == NULL) {
        ALOGW("libsec-ril is not loaded; audio HAL not admitted");
        return;
    }

    struct allowed_process* row = dlsym(secril, "allowedProcess");
    if (row != NULL && row->uid == AID_MEDIA && row->gid == -1 && row->name != NULL &&
        strcmp(row->name, "/system/bin/mediaserver") == 0) {
        row->uid = AID_AUDIOSERVER;
        row->name = audio_hal;
    } else {
        ALOGW("libsec-ril's client table is not the expected one; audio HAL not admitted");
    }
    dlclose(secril);
}
