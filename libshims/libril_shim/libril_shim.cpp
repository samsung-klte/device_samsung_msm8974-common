/*
 * Copyright (C) 2026 The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 */

#include <dlfcn.h>
#include <stdint.h>

#define EXPORT __attribute__((visibility("default")))

extern "C" {

// android::AudioSystem::getParameters(int, android::String8 const&)
// ARM32 C++ ABI passes non-trivial String8 return value via hidden sret pointer in r0.
EXPORT void* _ZN7android11AudioSystem13getParametersEiRKNS_7String8E(
        void* sret, int /*ioHandle*/, const void* /*keys*/) {
    using Str8Ctor = void* (*)(void*, const char*);
    static auto ctor = reinterpret_cast<Str8Ctor>(
            dlsym(RTLD_DEFAULT, "_ZN7android7String8C1EPKc"));
    if (ctor != nullptr) {
        return ctor(sret, "");
    }
    *reinterpret_cast<const char**>(sret) = "";
    return sret;
}

// android::AudioSystem::setParameters(int, android::String8 const&)
EXPORT int32_t _ZN7android11AudioSystem13setParametersEiRKNS_7String8E(
        int /*ioHandle*/, const void* /*keyValuePairs*/) {
    return 0;
}

// android::AudioSystem::setErrorCallback(void (*)(int))
EXPORT void _ZN7android11AudioSystem16setErrorCallbackEPFviE(void (*/*cb*/)(int)) {
}

}  // extern "C"
