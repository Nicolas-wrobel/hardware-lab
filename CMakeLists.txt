cmake_minimum_required(VERSION 3.28)

project(HardwareLab
    VERSION 0.0.1
    DESCRIPTION "Local hardware diagnostics and performance laboratory"
    LANGUAGES CXX)

# HardwareLab supports x86-64 targets only (ADR-0001). Refuse anything else explicitly
# instead of silently producing a binary for another architecture.
if(NOT CMAKE_SIZEOF_VOID_P EQUAL 8)
    message(FATAL_ERROR
        "HardwareLab requires an x86-64 target, but the compiler targets "
        "${CMAKE_SIZEOF_VOID_P}-byte pointers. On Windows, configure from an x64 "
        "developer environment (see docs/development.md, section 3.2).")
endif()
if(MSVC AND NOT CMAKE_CXX_COMPILER_ARCHITECTURE_ID STREQUAL "x64")
    message(FATAL_ERROR
        "MSVC targets '${CMAKE_CXX_COMPILER_ARCHITECTURE_ID}', expected 'x64'. "
        "Configure from an x64 developer environment (see docs/development.md, section 3.2).")
endif()

# Build information records one build type per build directory (NFR-002), which requires
# a single-configuration generator such as Ninja.
get_property(hwlab_is_multi_config GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
if(hwlab_is_multi_config)
    message(FATAL_ERROR
        "HardwareLab requires a single-configuration generator (use the Ninja presets).")
endif()

# Request standard C++ (-std=c++20, not -std=gnu++20) for every target (coding-standards §2).
set(CMAKE_CXX_EXTENSIONS OFF)

set(HWLAB_SANITIZERS "" CACHE STRING
    "Sanitizers for project targets (GCC/Clang only), for example 'address;undefined'")
option(HWLAB_ENABLE_CLANG_TIDY "Run clang-tidy on project targets during the build" OFF)

list(APPEND CMAKE_MODULE_PATH "${PROJECT_SOURCE_DIR}/cmake")
include(HwlabTargetSettings)
include(HwlabBuildInfo)

add_subdirectory(libs/core)
