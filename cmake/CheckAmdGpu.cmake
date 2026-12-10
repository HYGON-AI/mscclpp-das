# Copyright (c) Microsoft Corporation.
# Licensed under the MIT license.

set(AMD_FOUND "FALSE")
set(AMD_GPU_ARCH "")

# Resolve the ROCm/HIP installation root. Prefer the ROCM_PATH environment
# variable (set by ROCm's env.sh and by Hygon DTK), then well-known locations.
if(NOT ROCM_PATH)
    if(DEFINED ENV{ROCM_PATH} AND NOT "$ENV{ROCM_PATH}" STREQUAL "")
        set(ROCM_PATH "$ENV{ROCM_PATH}")
    elseif(EXISTS "/opt/rocm")
        set(ROCM_PATH "/opt/rocm")
    elseif(EXISTS "/opt/dtk")
        set(ROCM_PATH "/opt/dtk")
    endif()
endif()

if(ROCM_PATH)
    set(CMAKE_PREFIX_PATH "${ROCM_PATH};${CMAKE_PREFIX_PATH}")
    # ROCm 5.6 needs these hints; Hygon DTK ships them under its own root.
    if(EXISTS "${ROCM_PATH}/lib/cmake/amd_comgr")
        set(ENV{amd_comgr_DIR} "${ROCM_PATH}/lib/cmake/amd_comgr")
    endif()
    if(EXISTS "${ROCM_PATH}/lib/cmake/AMDDeviceLibs")
        set(ENV{AMDDeviceLibs_DIR} "${ROCM_PATH}/lib/cmake/AMDDeviceLibs")
    endif()
endif()

find_package(hip QUIET)

if(NOT hip_FOUND)
    return()
endif()

enable_language(HIP)

set(CHECK_SRC "${CMAKE_CURRENT_SOURCE_DIR}/cmake/check_amd_gpu.hip")

try_run(RUN_RESULT COMPILE_SUCCESS
        SOURCES ${CHECK_SRC}
        RUN_OUTPUT_VARIABLE AMD_GPU_ARCH_OUTPUT)

if(COMPILE_SUCCESS AND RUN_RESULT EQUAL 0)
    string(STRIP "${AMD_GPU_ARCH_OUTPUT}" AMD_GPU_ARCH)
    if(AMD_GPU_ARCH MATCHES "^gfx[0-9a-f]+$")
        set(AMD_FOUND "TRUE")
        message(STATUS "Detected AMD GPU architecture: ${AMD_GPU_ARCH}")
    else()
        unset(AMD_GPU_ARCH)
    endif()
endif()
