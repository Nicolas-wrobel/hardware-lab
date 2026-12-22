include_guard(GLOBAL)

# Applies HardwareLab's compiler settings to one of the project's own targets:
# conformance flags, warnings (coding-standards §16), sanitizers and clang-tidy.
# Never call this function on third-party targets.
function(hwlab_configure_target target)
    set(gcc_clang_warnings
        -Wall
        -Wextra
        -Wpedantic
        -Wconversion
        -Wsign-conversion
        -Wshadow
        -Wold-style-cast
        -Wnon-virtual-dtor
        -Woverloaded-virtual
        -Wcast-align
        -Wformat=2
        -Wimplicit-fallthrough
        -Wdouble-promotion)

    if(CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
        target_compile_options(${target} PRIVATE
            ${gcc_clang_warnings}
            -Wduplicated-cond
            -Wduplicated-branches
            -Wlogical-op)
    elseif(CMAKE_CXX_COMPILER_ID STREQUAL "Clang"
           AND CMAKE_CXX_COMPILER_FRONTEND_VARIANT STREQUAL "GNU")
        target_compile_options(${target} PRIVATE ${gcc_clang_warnings})
    elseif(MSVC)
        target_compile_options(${target} PRIVATE /W4 /permissive- /utf-8 /Zc:__cplusplus)
    else()
        message(FATAL_ERROR
            "Unsupported compiler '${CMAKE_CXX_COMPILER_ID}' "
            "(supported: GCC and Clang on Linux, MSVC on Windows).")
    endif()

    if(HWLAB_SANITIZERS)
        if(MSVC)
            message(FATAL_ERROR "HWLAB_SANITIZERS is supported with GCC and Clang only.")
        endif()
        if("address" IN_LIST HWLAB_SANITIZERS AND "thread" IN_LIST HWLAB_SANITIZERS)
            message(FATAL_ERROR "AddressSanitizer and ThreadSanitizer cannot be combined.")
        endif()
        list(JOIN HWLAB_SANITIZERS "," sanitizer_list)
        # -fno-sanitize-recover=all: stop at the first finding so that a test fails visibly.
        target_compile_options(${target} PRIVATE
            -fsanitize=${sanitizer_list}
            -fno-omit-frame-pointer
            -fno-sanitize-recover=all)
        target_link_options(${target} PRIVATE -fsanitize=${sanitizer_list})
    endif()

    if(HWLAB_ENABLE_CLANG_TIDY)
        find_program(HWLAB_CLANG_TIDY_EXE NAMES clang-tidy-18 clang-tidy REQUIRED)
        set_target_properties(${target} PROPERTIES CXX_CLANG_TIDY "${HWLAB_CLANG_TIDY_EXE}")
    endif()
endfunction()
