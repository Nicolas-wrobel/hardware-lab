# Script mode (cmake -P): writes the build information source file.
# All inputs are passed with -D by hwlab_add_build_info() in HwlabBuildInfo.cmake.

foreach(input IN ITEMS HWLAB_TEMPLATE HWLAB_OUTPUT HWLAB_SOURCE_DIR HWLAB_VERSION
                       HWLAB_BUILD_TYPE HWLAB_COMPILER_ID HWLAB_COMPILER_VERSION
                       HWLAB_CXX_FLAGS HWLAB_SANITIZERS)
    if(NOT DEFINED ${input})
        message(FATAL_ERROR "HwlabWriteBuildInfo.cmake: ${input} is not defined.")
    endif()
endforeach()

# Source revision: `git describe` output, with "-dirty" when the working tree differs from
# that revision. `git describe --dirty` ignores untracked files, so `git status` is used
# instead: uncommitted new source files must also mark the build as dirty. Ignored files
# (such as build directories) are not reported by `git status --porcelain`.
set(HWLAB_SOURCE_REVISION "")
find_package(Git QUIET)
if(GIT_FOUND)
    execute_process(
        COMMAND "${GIT_EXECUTABLE}" describe --always --abbrev=12
        WORKING_DIRECTORY "${HWLAB_SOURCE_DIR}"
        RESULT_VARIABLE describe_result
        OUTPUT_VARIABLE describe_output
        ERROR_QUIET
        OUTPUT_STRIP_TRAILING_WHITESPACE)
    execute_process(
        COMMAND "${GIT_EXECUTABLE}" status --porcelain
        WORKING_DIRECTORY "${HWLAB_SOURCE_DIR}"
        RESULT_VARIABLE status_result
        OUTPUT_VARIABLE status_output
        ERROR_QUIET
        OUTPUT_STRIP_TRAILING_WHITESPACE)
    if(describe_result EQUAL 0 AND status_result EQUAL 0)
        set(HWLAB_SOURCE_REVISION "${describe_output}")
        if(NOT "${status_output}" STREQUAL "")
            string(APPEND HWLAB_SOURCE_REVISION "-dirty")
        endif()
    endif()
endif()

# A value that could not be determined is recorded as "unknown" (NFR-002).
foreach(value IN ITEMS HWLAB_VERSION HWLAB_SOURCE_REVISION HWLAB_BUILD_TYPE
                       HWLAB_COMPILER_ID HWLAB_COMPILER_VERSION)
    if("${${value}}" STREQUAL "")
        set(${value} "unknown")
    endif()
endforeach()

# Empty flags are a known value, not a missing one.
if("${HWLAB_CXX_FLAGS}" STREQUAL "")
    set(HWLAB_CXX_FLAGS "none")
endif()

# Values are embedded in C++ raw string literals delimited by )hwlab" — refuse any value
# that would terminate the literal early.
foreach(value IN ITEMS HWLAB_VERSION HWLAB_SOURCE_REVISION HWLAB_BUILD_TYPE
                       HWLAB_COMPILER_ID HWLAB_COMPILER_VERSION HWLAB_CXX_FLAGS
                       HWLAB_SANITIZERS)
    string(FIND "${${value}}" ")hwlab\"" position)
    if(NOT position EQUAL -1)
        message(FATAL_ERROR "HwlabWriteBuildInfo.cmake: ${value} contains ')hwlab\"'.")
    endif()
endforeach()

configure_file("${HWLAB_TEMPLATE}" "${HWLAB_OUTPUT}" @ONLY)
