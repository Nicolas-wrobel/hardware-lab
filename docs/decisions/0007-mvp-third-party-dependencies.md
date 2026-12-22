# ADR-0007 — MVP third-party dependencies

| | |
|---|---|
| Status | Accepted |
| Date | 2026-12-22 |
| Decided by | Owner (accepted on 2026-12-22) |

## Context

The repository instructions require GoogleTest and CTest for tests, and require that every
new dependency be justified (necessity, alternatives, version pinning, license, platform
support, maintenance cost). GoogleTest is not installed on the Linux development host
(verified 2026-12-22). The Windows host has not been inspected. The MVP CLI has a small
number of commands (inspect, list, run, show). No runtime dependency has been approved.

## Alternatives considered

### Test framework acquisition

1. **CMake `FetchContent` with a pinned release** (tag and archive hash): the same mechanism on
   Linux and Windows, no system installation, exact version recorded in the repository; needs
   network access on the first configure and a cached download afterwards.
2. **vcpkg manifest:** cross-platform package management, but introduces a package manager and
   its own configuration.
3. **System package** (for example the Ubuntu package): no download at configure time, but the
   version differs between machines and there is no equivalent on Windows.

### Command-line parsing

1. **Hand-written parsing:** sufficient for a few commands and options; no dependency; full
   control of error messages and exit statuses.
2. **A library such as CLI11 or cxxopts:** richer features, but a runtime dependency for a
   small surface.

## Decision

- **Runtime dependencies:** none beyond the C++ standard library and OS SDKs.
- **Test dependency:** GoogleTest acquired through `FetchContent`, pinned to a specific release
  by tag and archive hash. The exact version is chosen and verified when the test setup is
  implemented. Tests are registered with CTest.
- **Command-line parsing:** hand-written for the MVP.
- Any further dependency requires a new ADR.

## Consequences

- No system package installation is needed for GoogleTest.
- The first configure needs network access to download GoogleTest; later builds must not
  require it. Offline behaviour must be checked and documented in `docs/development.md`.
- On Windows, the MSVC runtime library selection must be consistent between GoogleTest and
  project targets; this must be verified natively.
- GoogleTest is distributed under the BSD 3-Clause license; the license is to be confirmed
  for the pinned release when it is selected.
- Hand-written argument parsing must be tested for invalid input (NFR-015).
