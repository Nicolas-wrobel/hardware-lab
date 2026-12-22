# HardwareLab — Development guide

| | |
|---|---|
| Status | Draft — M0 in progress |
| Last updated | 2026-12-23 |
| Related | [architecture.md](architecture.md), [coding-standards.md](coding-standards.md), [testing-strategy.md](testing-strategy.md) |

This guide explains how to prepare each development machine, which tool versions are
supported, and how to build and test HardwareLab.

> **Current state:** the build system does not exist yet. Sections 5 and 6 describe the
> planned presets and commands of milestone M0; they become valid once
> `CMakePresets.json` is added. Until then they are a plan, not a working procedure.

## 1. Supported toolchains

### 1.1 Minimum versions

The minimum version of each tool is the oldest version actually verified on a project
machine. Older versions may work but are not supported. This resolves TBD-06 in
[requirements.md](requirements.md).

| Tool | Minimum | Platform |
|---|---|---|
| CMake | 3.28 | Linux, Windows |
| Ninja | 1.11 | Linux, Windows |
| GCC | 13.3 | Linux |
| Clang | 18.1 | Linux |
| MSVC | 19.51 (Visual Studio Build Tools 2026, 18.11) | Windows |
| clang-format / clang-tidy | major version 18 | Linux; Windows (clang-format) |

CMake 3.28 supports `CMakePresets.json` schema versions up to 8, which is the schema used
by the project.

### 1.2 Verified machines

| Item | Linux laptop (L1) | Windows gaming PC (L3) |
|---|---|---|
| Verified on | 2026-12-22 | 2026-12-22 (reported by the owner) |
| Operating system | Ubuntu 24.04.4 LTS, x86-64 | Windows 11 Pro 26H2, AMD64 |
| Compiler | GCC 13.3.0, Clang 18.1.3 | MSVC 19.51.36260 for x64 |
| CMake | 3.28.3 | 4.3.1-msvc1 (bundled with Build Tools 2026) |
| Ninja | 1.11.1 | 1.13.2 (bundled with Build Tools 2026) |
| clang-format / clang-tidy | 18.1.3 | Not installed yet (section 3.3) |
| Git | 2.43.0 | 2.56.0, `core.autocrlf=true` |

Evidence levels (L1, L2, L3) are defined in [testing-strategy.md](testing-strategy.md).

## 2. Preparing the Linux laptop

All required tools are installed (section 1.2). No additional system package is needed
for M0. GoogleTest is downloaded by CMake at the first configure (section 7); it is not
installed system-wide.

## 3. Preparing the Windows gaming PC

### 3.1 Build Tools 2026

Visual Studio Build Tools 2026 must include the **Desktop development with C++** workload
with at least:

- MSVC x64/x86 build tools (latest);
- Windows 11 SDK;
- C++ CMake tools for Windows (provides CMake and Ninja).

These components are installed on the owner's PC (verified with `vswhere`). Visual Studio
Community 2019 is also installed on that machine; it is not used by the project.

### 3.2 Always work in an x64 environment

MSVC is only available in a developer environment, and the default
*Developer PowerShell for VS 2026* opens an **x86 (32-bit)** environment. With the Ninja
generator, CMake uses whichever `cl` the environment provides, so building from an x86
environment would silently produce 32-bit binaries. The build refuses non-x86-64 targets
(planned for M0), but the environment must still be x64.

Use one of:

- **x64 Native Tools Command Prompt for VS 2026** (Start menu) — verified on the owner's
  PC: `cl` reports `for x64`;
- in PowerShell (not yet verified on the owner's PC):

  ```powershell
  $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
  $path = & $vswhere -products Microsoft.VisualStudio.Product.BuildTools -latest -property installationPath
  & "$path\Common7\Tools\Launch-VsDevShell.ps1" -Arch amd64 -HostArch amd64
  ```

Check with `cl`: the banner must end with `for x64`.

### 3.3 clang-format

The project requires the same clang-format major version (18) on both platforms. On
Windows, install LLVM 18.1.8 from the official LLVM release page (asset
`LLVM-18.1.8-win64.exe` of release `llvmorg-18.1.8` on
[github.com/llvm/llvm-project/releases](https://github.com/llvm/llvm-project/releases/tag/llvmorg-18.1.8)).
It also provides clang-tidy 18. Verify with `clang-format --version`.

This is needed only before editing or formatting code on Windows.

### 3.4 Git line endings

The owner's Windows Git uses `core.autocrlf=true`. The repository's `.gitattributes`
overrides this for tracked files: text files are checked out with LF on every platform,
and test fixtures are never converted. Clone the repository on Windows only after
`.gitattributes` is present on the remote branch.

### 3.5 Editor

VS Code is used on both platforms, with the **C/C++** and **CMake Tools** extensions from
Microsoft.

- CMake Tools reads `CMakePresets.json`. Whether it sets up the MSVC x64 environment by
  itself is to be verified in M0. A reliable fallback is to open the x64 environment
  (section 3.2), change to the repository directory and run `code .`.
- The C/C++ extension bundles its own clang-format, whose version may differ from 18. Point
  the extension to the LLVM 18 binary (`C_Cpp.clang_format_path` setting) in local,
  uncommitted settings.

## 4. Repository layout

See [architecture.md](architecture.md), section 12.

## 5. Presets (planned for M0)

Each preset builds in `build/<preset-name>`. Presets are shown only on the matching host
operating system.

| Preset | Toolchain | Build type | Notes |
|---|---|---|---|
| `linux-gcc-debug`, `linux-gcc-release` | GCC | Debug, Release | |
| `linux-clang-debug`, `linux-clang-release` | Clang | Debug, Release | |
| `linux-gcc-asan`, `linux-clang-asan` | GCC, Clang | Debug | AddressSanitizer + UndefinedBehaviorSanitizer; warnings not treated as errors |
| `linux-gcc-strict`, `linux-clang-strict` | GCC, Clang | Release | Warnings as errors; clang-tidy enabled in the Clang variant |
| `windows-msvc-debug`, `windows-msvc-release`, `windows-msvc-strict` | MSVC x64 | Debug, Release, Release | Strict variant treats warnings as errors |

Strict presets use Release because some GCC warnings are only reported when optimisation
is enabled. Reported performance always comes from a Release build (NFR-004).

## 6. Commands (planned for M0)

```sh
cmake --preset linux-gcc-debug            # configure
cmake --build --preset linux-gcc-debug    # build
ctest --preset linux-gcc-debug            # run all tests
ctest --preset linux-gcc-debug -L unit    # run one test category
```

On Windows, run the same commands with a `windows-msvc-*` preset from an x64 environment.

Formatting and static analysis:

- format check: `clang-format --dry-run --Werror` on the source files (exact invocation
  defined in M0);
- clang-tidy: runs during the build of `linux-clang-strict`.

Before every commit: zero warnings, formatting clean, all tests passing on the presets
used (coding-standards, section 16.3).

## 7. Third-party dependencies

GoogleTest v1.18.0 (BSD-3-Clause, requires C++17 and CMake ≥ 3.16) is fetched by CMake
`FetchContent`, pinned to commit `063de7e9578f82b369302001269680b4b1553359` (tag `v1.18.0`)
— see [ADR-0007](decisions/0007-mvp-third-party-dependencies.md). The first configure needs
network access. Behaviour of later configures without network access is to be verified and
documented in M0.

## 8. Files kept out of Git

Build directories, `CMakeUserPresets.json`, editor-local settings and raw measurement
files (`local/`) are ignored (see `.gitignore`).
