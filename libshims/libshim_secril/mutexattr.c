/*
 * SPDX-FileCopyrightText: 2026 eightscrow
 * SPDX-License-Identifier: Apache-2.0
 */

/*
 * libsec-ril calls pthread_mutexattr_settype() on mutex attributes it never
 * initialized: it does not call pthread_mutexattr_init() at all. Its list
 * class leaves the list id in that stack slot, so some ids set the
 * process-shared and priority-inheritance bits of the attribute. bionic
 * rejects a process-shared priority-inheritance mutex on 32-bit, the mutex
 * stays a normal one, and the list deadlocks when it locks it a second
 * time, which stops the RIL before it talks to the modem.
 *
 * This library is linked into libsec-ril as its first DT_NEEDED entry, so
 * its pthread_mutexattr_settype() is the one libsec-ril finds. For calls
 * from libsec-ril it initializes the attribute before setting the type;
 * other callers get bionic's function unchanged.
 */

#define _GNU_SOURCE
#include <dlfcn.h>
#include <errno.h>
#include <pthread.h>
#include <string.h>

typedef int (*settype_fn)(pthread_mutexattr_t*, int);

static pthread_once_t settype_once = PTHREAD_ONCE_INIT;
static settype_fn settype_impl;

static void resolve_settype(void) {
    void* libc = dlopen("libc.so", RTLD_NOW | RTLD_NOLOAD);
    if (libc != NULL) {
        settype_impl = (settype_fn)dlsym(libc, "pthread_mutexattr_settype");
        dlclose(libc);
    }
}

static settype_fn real_settype(void) {
    pthread_once(&settype_once, resolve_settype);
    return settype_impl;
}

static int called_from_secril(const void* addr) {
    Dl_info info;
    const char* name;

    if (dladdr(addr, &info) == 0 || info.dli_fname == NULL) {
        return 0;
    }
    name = strrchr(info.dli_fname, '/');
    name = name != NULL ? name + 1 : info.dli_fname;
    return strcmp(name, "libsec-ril.so") == 0;
}

int pthread_mutexattr_settype(pthread_mutexattr_t* attr, int type) {
    settype_fn fn = real_settype();

    if (fn == NULL) {
        return EINVAL;
    }
    if (called_from_secril(__builtin_return_address(0))) {
        int ret = pthread_mutexattr_init(attr);
        if (ret != 0) {
            return ret;
        }
    }
    return fn(attr, type);
}
