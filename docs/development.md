# HardwareLab — Development guide

| | |
|---|---|
| Status | Draft — M0 in progress |
| Last updated | 2026-12-23 |
| Related | [architecture.md](architecture.md), [coding-standards.md](coding-standards.md), [testing-strategy.md](testing-strategy.md), [roadmap.md](roadmap.md) |

This guide explains how to prepare each development machine, which tool versions are
supported, and how to build, test and validate HardwareLab.

## 0. Current state and command status

Every command in this guide carries one of these statuses:

| Status | Meaning |
|---|---|
| **Available — verified (L1)** | Exists and was run successfully on the Linux laptop |
| **Available — not yet validated (L3)** | Exists, but has not yet been run on the Windows gaming PC |
| **Planned (M0)** | Does not exist yet; will be added and validated during milestone M0 |

State on 2026-12-23 (commit `0e55b65`):

- **Available:** configure and build presets for Linux (verified, zero compiler warnings)
  and Windows (not yet validated); the `hwlab_core` library with generated build
  information.
- **Planned (M0):** test presets and GoogleTest; `.clang-format` and `.clang-tidy`; the
  `hardwarelab` executable; Windows validation; continuous integration.

Evidence levels L1, L2 and L3 are defined in [testing-strategy.md](testing-strategy.md).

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

CMake 3.28 supports `CMakePresets.json` schema versions up to 8, the schema used by the
project.

### 1.2 Verified machines

| Item | Linux laptop (L1) | Windows gaming PC (L3) |
|---|---|---|
| Verified on | 2026-12-22 | 2026-12-22 (reported by the owner) |
| Operating system | Ubuntu 24.04.4 LTS, x86-64 | Windows 11 Pro 26H2, AMD64 |
| Compiler | GCC 13.3.0, Clang 18.1.3 | MSVC 19.51.36260 for x64 |
| Windows SDK | — | **To verify** (M0-08) |
| CMake | 3.28.3 | 4.3.1-msvc1 (bundled with Build Tools 2026) |
| Ninja | 1.11.1 | 1.13.2 (bundled with Build Tools 2026) |
| clang-format / clang-tidy | 18.1.3 | Not installed yet (section 3.3) |
| Debugging tools | gdb 15.1, lldb 18.1.3, valgrind 3.22 | **To verify** (M0-08) |
| Git | 2.43.0 | 2.56.0, `core.autocrlf=true` |

## 2. Preparing the Ubuntu laptop

All required tools are installed (section 1.2): GCC and Clang compilers, CMake, Ninja,
clang-format, clang-tidy and debuggers. No additional system package is needed for M0.
GoogleTest will be downloaded by CMake at configure time (section 13); it is never installed
system-wide.

## 3. Preparing the Windows gaming PC

### 3.1 Build Tools 2026 (MSVC, Windows SDK, CMake, Ninja)

Visual Studio Build Tools 2026 must include the **Desktop development with C++** workload
with at least:

- MSVC x64/x86 build tools (latest);
- Windows 11 SDK;
- C++ CMake tools for Windows (provides CMake and Ninja).

The MSVC and CMake components are installed on the owner's PC (verified with `vswhere`);
the installed Windows SDK version is still to be recorded. Visual Studio Community 2019 is
also installed on that machine; it is not used by the project.

### 3.2 Always work in an x64 environment

MSVC is only available in a developer environment, and the default
*Developer PowerShell for VS 2026* opens an **x86 (32-bit)** environment. With the Ninja
generator, CMake uses whichever `cl` the environment provides. The build refuses
non-x86-64 targets with an explicit message, but the environment must be x64 to build at
all.

Use one of:

- **x64 Native Tools Command Prompt for VS 2026** (Start menu) — verified on the owner's
  PC: `cl` reports `for x64`;
- in PowerShell — **not yet verified** on the owner's PC:

  ```powershell
  $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
  $path = & $vswhere -products Microsoft.VisualStudio.Product.BuildTools -latest -property installationPath
  & "$path\Common7\Tools\Launch-VsDevShell.ps1" -Arch amd64 -HostArch amd64
  ```

Check with `cl`: the banner must end with `for x64`. In that environment,
`echo %WindowsSDKVersion%` (Command Prompt) or `$env:WindowsSDKVersion` (PowerShell) is
expected to show the SDK version — to be confirmed in M0-08.

### 3.3 clang-format

The project requires the same clang-format major version (18) on both platforms. On
Windows, install LLVM 18.1.8 from the official release (asset `LLVM-18.1.8-win64.exe` of
release
[`llvmorg-18.1.8`](https://github.com/llvm/llvm-project/releases/tag/llvmorg-18.1.8)),
which also provides clang-tidy 18. Verify with `clang-format --version`. This is needed
only before editing or formatting code on Windows.

### 3.4 Git line endings

The owner's Windows Git uses `core.autocrlf=true`. The repository's `.gitattributes`
overrides it for tracked files: text files are checked out with LF on every platform, and
test fixtures are never converted.

## 4. VS Code

VS Code is used on both platforms with the Microsoft **C/C++** and **CMake Tools**
extensions. Editor settings stay local and are not committed.

- **Presets:** CMake Tools reads `CMakePresets.json` and lists the presets of the host
  operating system.
- **MSVC environment:** whether CMake Tools sets up the MSVC x64 environment by itself is
  **to verify** in M0-08. Reliable fallback: open the x64 environment (section 3.2), change
  to the repository directory and run `code .`.
- **clang-format:** the C/C++ extension bundles its own clang-format, whose version may
  differ from 18. Point it to the version 18 binary with the `C_Cpp.clang_format_path`
  setting.
- **Debugging:** the C/C++ extension debugs with gdb or lldb on Linux and with the MSVC
  debugger on Windows. The exact configuration is **to verify** once an executable exists
  (M0-07, M0-08).

## 5. Preset strategy

- **Naming:** `<os>-<compiler>-<variant>`, for example `linux-clang-asan`.
- **Composition:** visible presets combine small hidden presets — `base` (Ninja,
  `build/<preset>` directory, `compile_commands.json`), `linux` / `windows` (host
  condition; Windows forces `cl` and x64), compiler (`gcc`, `clang`), and variant (`debug`,
  `release`, `asan`, `strict`).
- **Filtering:** `cmake --list-presets` shows only the presets of the host operating system.
- **Variants:** `debug` for development; `release` for performance work (NFR-004); `asan`
  for AddressSanitizer + UndefinedBehaviorSanitizer; `strict` for Release with warnings as
  errors (some GCC warnings require optimisation).

| Preset | Toolchain | Build type | Configure + build | Test |
|---|---|---|---|---|
| `linux-gcc-debug`, `linux-gcc-release` | GCC | Debug, Release | Available — verified (L1) | Planned (M0) |
| `linux-clang-debug`, `linux-clang-release` | Clang | Debug, Release | Available — verified (L1) | Planned (M0) |
| `linux-gcc-asan`, `linux-clang-asan` | GCC, Clang | Debug + sanitizers | Available — verified (L1) | Planned (M0) |
| `linux-gcc-strict`, `linux-clang-strict` | GCC, Clang | Release, warnings as errors | Available — verified (L1) | Planned (M0) |
| `windows-msvc-debug`, `-release`, `-strict` | MSVC x64 | Debug, Release, Release | Available — not yet validated (L3) | Planned (M0) |

clang-tidy in `linux-clang-strict` is **Planned (M0)**: the option exists, but the preset
does not enable it until `.clang-tidy` is added.

## 6. Building

**Available — verified (L1):**

```sh
cmake --list-presets                       # presets for this operating system
cmake --preset linux-gcc-debug             # configure into build/linux-gcc-debug
cmake --build --preset linux-gcc-debug     # build
```

Any Linux preset name from section 5 can replace `linux-gcc-debug`.

**Available — not yet validated (L3):** the same commands with a `windows-msvc-*` preset, run
from an x64 environment (section 3.2).

## 7. Testing

**Planned (M0)** — examples, not yet usable:

```sh
ctest --preset linux-gcc-debug             # all tests
ctest --preset linux-gcc-debug -L unit     # one category (unit, integration, cli, os_contract)
```

Test categories, labels and conventions are defined in
[testing-strategy.md](testing-strategy.md).

## 8. Formatting and static analysis

**Planned (M0)** — not yet usable:

- format check with clang-format 18 in `--dry-run --Werror` mode over all sources (exact
  invocation defined with `.clang-format`);
- clang-tidy during the build of `linux-clang-strict`.

Rule before every commit: zero warnings, formatting clean, tests passing on the presets used
([coding-standards.md](coding-standards.md), section 16.3).

## 9. Debug builds and sanitizers

- `*-debug` presets: no optimisation, debug information.
- `*-asan` presets (**Available — verified (L1)** for building): AddressSanitizer and
  UndefinedBehaviorSanitizer; a finding stops the program. LeakSanitizer is enabled by
  default with AddressSanitizer on Linux. Running tests under sanitizers becomes possible
  with the test presets (**Planned (M0)**).
- Sanitizer presets never treat warnings as errors; warnings are covered by the strict
  presets.
- Debug and sanitizer builds are never performance evidence (NFR-004).
- ThreadSanitizer will get its own preset when threads are introduced.

## 10. Build information

`hwlab_core` embeds how the binary was built (FR-108): version, source revision, build type,
compiler, flags and sanitizers. The generator runs on every build; the file and the object
are only rebuilt when a value changes.

- The source revision is the `git describe` output; `-dirty` is appended when the working
  tree has uncommitted changes, **including untracked files** (ignored files excluded).
- A value that cannot be determined is `unknown`.
- Displaying it with `hardwarelab --version` is **Planned (M0)**.

## 11. Git workflow

- **One branch per issue**, named `<issue-number>-<short-slug>` (for example
  `3-googletest-integration`), starting with M0-03.
- **One pull request per issue**, whose description contains `Closes #<number>`, a summary,
  and the verification actually performed (with evidence level) and not performed.
- **Squash merge:** each issue becomes one commit on `main`. Delete the branch after merging.
- **Commit messages:** `type: summary` in the imperative mood; the body explains why.
  Types: `build`, `docs`, `feat`, `fix`, `test`, `refactor`, `chore`.
- `main` must always build. No force push to `main`, no history rewriting.
- Claude commits and pushes only with the owner's explicit authorization.
- Until continuous integration exists (M0), each pull request reports the local L1
  verification; afterwards, CI checks must pass before merging.

## 12. Validation on two machines

| Level | Who | How |
|---|---|---|
| L1 — Linux laptop | Claude or the owner | Configure, build (and later test) every Linux preset; report the results in the pull request |
| L2 — hosted CI | Automatic (after M0 sets up CI) | Linux and Windows jobs on every push and pull request |
| L3 — Windows gaming PC | The owner | Pull the branch, open an x64 environment, run the `windows-msvc-*` presets, paste the commands and their output in the issue or pull request |

When a requirement needs a demonstration (D), the session is also summarised in a validation
record ([testing-strategy.md](testing-strategy.md), section 9). A Linux-only result never
validates Windows behaviour.

## 13. Third-party dependencies

**Planned (M0):** GoogleTest v1.18.0 (BSD-3-Clause, requires C++17 and CMake ≥ 3.16), fetched
by CMake `FetchContent` and pinned to commit `063de7e9578f82b369302001269680b4b1553359` (tag
`v1.18.0`) — see [ADR-0007](decisions/0007-mvp-third-party-dependencies.md). The first
configure will need network access; offline behaviour will be verified and documented.

## 14. Files kept out of Git

Build directories, `CMakeUserPresets.json`, editor-local settings and raw measurement files
(`local/`) are ignored (see `.gitignore`).
