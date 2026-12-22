# ADR-0001 — C++20, CMake, Linux and Windows x86-64

| | |
|---|---|
| Status | Accepted |
| Date | 2026-12-22 |
| Decided by | Owner (confirmed in repository instructions and during planning) |

## Context

HardwareLab restarts from an empty repository as a native hardware diagnostics and
benchmarking laboratory. A previous project based on Rust and C# is not continued. The
project must run on the owner's Linux and Windows PCs, access native OS APIs, measure
performance with low overhead, and serve as a vehicle for rebuilding expertise in modern
C++ and systems programming.

Tools verified on the Linux development host (2026-12-22): CMake 3.28.3, Ninja 1.11.1,
GCC 13.3.0, Clang 18.1.3, clang-format and clang-tidy 18.1.3. Windows tools have not yet
been verified.

## Alternatives considered

- **Rust:** strong safety guarantees and good tooling, but it is the direction of the
  previous project, and the learning goal is modern C++.
- **C# / .NET:** familiar to the owner, but managed runtime overhead and indirect native
  access conflict with low-level measurement and with the learning goal.
- **C++23 instead of C++20:** offers `std::expected` and other improvements, but compiler and
  standard library support is less uniform across GCC, Clang and MSVC; C++20 is the safer
  baseline.
- **Build systems other than CMake (Meson, Bazel, MSBuild only):** CMake has the broadest
  support across GCC, Clang, MSVC, IDEs and Qt.

## Decision

- Language: C++20 with the standard library.
- Build: CMake with Ninja; GCC and Clang on Linux, MSVC on Windows.
- Targets: Ubuntu 24.04 and Windows 11, x86-64 only.
- Minimum tool versions are set only after verification on both operating systems (TBD-06).

## Consequences

- C++23 features such as `std::expected` are not available; alternatives are needed (see
  ADR-0004).
- Code must compile without warnings on three compilers; behavioural differences must be
  tested natively on each OS.
- Other operating systems and architectures are not supported targets.
- A Windows toolchain verification is required before fixing minimum versions.
