// Copyright (c) Microsoft Corporation.
// Licensed under the MIT license.

#include <hip/hip_runtime.h>

#include <cstdio>
#include <cstring>

__global__ void kernel() {}

int main() {
    int cnt;
    hipError_t err = hipGetDeviceCount(&cnt);
    if (err != hipSuccess || cnt == 0) {
        return 1;
    }
    hipDeviceProp_t properties;
    if (hipGetDeviceProperties(&properties, 0) != hipSuccess) {
        return 1;
    }
    char arch[256] = {};
    std::strncpy(arch, properties.gcnArchName, sizeof(arch) - 1);
    // gcnArchName may carry feature suffixes such as ":sramecc+:xnack-".
    char* suffix = std::strchr(arch, ':');
    if (suffix != nullptr) {
        *suffix = '\0';
    }
    std::printf("%s\n", arch);
    return 0;
}
