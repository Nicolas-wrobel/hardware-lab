# HardwareLab

HardwareLab is a local laboratory for hardware diagnostics, benchmarking and performance
analysis of one's own PCs, written in C++20. It is also a personal learning project in
systems and scientific programming.

## Status

**Early development — milestone M0 Foundation.** HardwareLab has no user-facing features
yet: there is no executable to run.

## Goals

- Inspect a machine (operating system, CPU, memory) and state explicitly why any
  information is unavailable.
- Run deterministic benchmarks whose results are verified before any performance figure is
  reported.
- Record the context of every measurement so that it can be reproduced, and report
  dispersion alongside central tendency.
- Work locally, read-only and with ordinary user permissions: no network access, no
  account, no telemetry.

## What exists today

- Design documentation: vision, requirements, architecture, decision records, coding
  standards, testing strategy and roadmap.
- A CMake build with presets for Linux (GCC, Clang) and Windows (MSVC).
- A core library that embeds build information (version, source revision, compiler and
  flags).

All of this has been verified on Linux only; Windows validation is pending.

## Target platforms

| Platform | Status |
|---|---|
| Ubuntu 24.04, x86-64 (GCC, Clang) | Builds verified |
| Windows 11, x86-64 (MSVC) | Not yet validated |

Other operating systems and architectures are not supported.

## Documentation

- [Project guide](PROJECT_GUIDE.md) — entry point and reading order
- [Development guide](docs/development.md) — toolchains, setup and build commands
- [Roadmap](docs/roadmap.md) — milestones

## Contributions

This is a personal project; external contributions are not expected at this stage.

## License

[MIT](LICENSE)
