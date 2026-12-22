#pragma once

#include <string_view>

namespace hwlab::core {

/// How this HardwareLab binary was built (FR-108, NFR-002).
///
/// All views refer to string literals with static storage duration: they remain valid for
/// the whole program. A value that could not be determined is "unknown".
struct BuildInfo {
    std::string_view version;          ///< Project version, for example "0.0.1".
    std::string_view source_revision;  ///< `git describe` output; "-dirty" if uncommitted changes.
    std::string_view build_type;       ///< CMake build type, for example "Release".
    std::string_view compiler_id;      ///< CMake compiler identifier: "GNU", "Clang" or "MSVC".
    std::string_view compiler_version; ///< For example "13.3.0".
    std::string_view cxx_flags;        ///< Base and build-type compiler flags, or "none".
    std::string_view sanitizers;       ///< Enabled sanitizers separated by commas, or "none".
};

/// Returns the build information of this binary.
[[nodiscard]] BuildInfo build_info() noexcept;

} // namespace hwlab::core
