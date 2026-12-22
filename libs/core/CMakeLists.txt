add_library(hwlab_core STATIC)
add_library(hwlab::core ALIAS hwlab_core)

target_sources(hwlab_core
    PUBLIC
        FILE_SET HEADERS
        BASE_DIRS include
        FILES
            include/hwlab/core/build_info.hpp)

target_compile_features(hwlab_core PUBLIC cxx_std_20)
hwlab_configure_target(hwlab_core)
hwlab_add_build_info(hwlab_core "${CMAKE_CURRENT_SOURCE_DIR}/src/build_info.cpp.in")
