include_guard(GLOBAL)

set(HWLAB_BUILD_INFO_SCRIPT "${CMAKE_CURRENT_LIST_DIR}/HwlabWriteBuildInfo.cmake")

# Adds to <target> a generated source file describing how HardwareLab was built
# (FR-108, NFR-002), produced from <template> by HwlabWriteBuildInfo.cmake.
#
# The generator runs on every build so that the source revision stays accurate.
# configure_file() rewrites the file only when its content changes, so the target is
# recompiled only when a recorded value actually changes.
function(hwlab_add_build_info target template)
    set(output "${CMAKE_CURRENT_BINARY_DIR}/generated/build_info.cpp")

    if(CMAKE_BUILD_TYPE)
        set(build_type "${CMAKE_BUILD_TYPE}")
        string(TOUPPER "${CMAKE_BUILD_TYPE}" build_type_upper)
        set(cxx_flags "${CMAKE_CXX_FLAGS} ${CMAKE_CXX_FLAGS_${build_type_upper}}")
    else()
        set(build_type "")
        set(cxx_flags "${CMAKE_CXX_FLAGS}")
    endif()
    string(STRIP "${cxx_flags}" cxx_flags)

    if(HWLAB_SANITIZERS)
        list(JOIN HWLAB_SANITIZERS "," sanitizers)
    else()
        set(sanitizers "none")
    endif()

    add_custom_target(${target}_build_info
        COMMAND "${CMAKE_COMMAND}"
            "-DHWLAB_TEMPLATE=${template}"
            "-DHWLAB_OUTPUT=${output}"
            "-DHWLAB_SOURCE_DIR=${PROJECT_SOURCE_DIR}"
            "-DHWLAB_VERSION=${PROJECT_VERSION}"
            "-DHWLAB_BUILD_TYPE=${build_type}"
            "-DHWLAB_COMPILER_ID=${CMAKE_CXX_COMPILER_ID}"
            "-DHWLAB_COMPILER_VERSION=${CMAKE_CXX_COMPILER_VERSION}"
            "-DHWLAB_CXX_FLAGS=${cxx_flags}"
            "-DHWLAB_SANITIZERS=${sanitizers}"
            -P "${HWLAB_BUILD_INFO_SCRIPT}"
        BYPRODUCTS "${output}"
        COMMENT "Updating HardwareLab build information"
        VERBATIM)

    target_sources(${target} PRIVATE "${output}")
    add_dependencies(${target} ${target}_build_info)
endfunction()
