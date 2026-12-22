# HardwareLab — Coding standards

| | |
|---|---|
| Status | Accepted by the owner on 2026-12-22 |
| Last updated | 2026-12-22 |
| Related | [architecture.md](architecture.md), [testing-strategy.md](testing-strategy.md), [decisions/](decisions/README.md) |

## 1. Purpose and how to read this document

These standards describe how HardwareLab C++ code is written, built and reviewed. They
apply the C++ Core Guidelines and official tool documentation to this project's needs.
HardwareLab is also a learning project, so every important rule carries a short
**Rationale** explaining *why* it exists.

- **must** — mandatory; a deviation requires a justification (section 22).
- **should** — expected; deviate only with a good, stated reason.
- **may** — permitted.

Accepted ADRs take precedence over this document. This document imposes no design
patterns and no size or complexity thresholds: cohesion of functions and classes is a
matter of judgement in review.

References are listed in section 23 with their verification status. Core Guidelines rules
are cited as `CG <id>` (for example `CG R.1`).

## 2. Language baseline

- Code **must** be standard C++20, without compiler extensions (`CXX_EXTENSIONS OFF`).
  *Rationale:* CMake enables extensions by default (for example `-std=gnu++20`); disabling
  them keeps GCC, Clang and MSVC behaviour aligned.
- C++20 modules and coroutines **must not** be used in the MVP.
  *Rationale:* tooling support for modules is still uneven across our three compilers and
  CMake; coroutines have no use case yet. Revisit through an ADR if a need appears.
- Behaviour **must not** rely on undefined, unspecified or implementation-defined behaviour
  unless isolated, documented and justified.

## 3. Naming

| Element | Style | Example |
|---|---|---|
| Types (classes, structs, aliases), concepts, enumerations | `PascalCase` | `SystemReport`, `Workload`, `CapabilityStatus` |
| Template parameters | `PascalCase` | `T`, `Value` |
| Functions and member functions | `snake_case` | `inspect_system()`, `to_string()` |
| Variables, parameters, `constexpr` constants | `snake_case` | `repetition_count`, `max_workload_size` |
| Private and protected data members | `m_` + `snake_case` | `m_samples` |
| Public data members of plain `struct`s | `snake_case`, no prefix | `report.os_name` |
| Enumerators | `snake_case` | `CapabilityStatus::permission_denied` |
| Namespaces | `snake_case` | `hwlab::core`, `hwlab::platform`, `hwlab::cli`, `detail` |
| Macros (avoid) | `HWLAB_UPPER_CASE` | `HWLAB_ASSERT` |
| CMake targets | `snake_case`, `hwlab_` prefix, `hwlab::` alias | `hwlab_core` / `hwlab::core` |

- Names **should** describe intent and include the unit when a quantity is stored in a raw
  type (`duration_ns`, `size_bytes`); prefer unit-carrying types (section 13).
- Abbreviations **should** be avoided unless standard in the domain (`cpu`, `os`, `cpuid`).
- Internal helpers that must appear in headers **should** live in a `detail` namespace.

*Rationale:* `CG NL.8` asks for a consistent naming style. `CG NL.10` suggests
`underscore_style` as a default "only if you have a choice"; this project keeps
`snake_case` for functions and variables, like the standard library, and uses
`PascalCase` for types so that types and values are easy to tell apart. The `m_` prefix
makes member access visible in function bodies and avoids shadowing parameters.

## 4. Files and directories

- Source files use `snake_case` with extensions `.hpp` (headers) and `.cpp` (sources).
- Public headers live under `libs/<lib>/include/hwlab/<lib>/` and are included by their full
  path from the include root: `#include "hwlab/core/units.hpp"`.
- Project headers **must** be included with double quotes; standard library, OS and
  third-party headers with angle brackets.
  *Rationale:* this separation keeps project headers out of any "external header"
  treatment (section 16) so that their warnings are never hidden.
- Each header **must** start with `#pragma once`.
  *Rationale:* `CG SF.8` recommends standard `#include` guards and notes that `#pragma once`
  is "not standard and it is not portable". This project deliberately deviates: all three
  target compilers support it, and it removes the risk of two headers sharing a guard name.
- Test files are named `<unit>_test.cpp` and mirror the structure of the code they test.
- One cohesive unit per header/source pair; no fixed limit on file length.

## 5. Formatting

- `.clang-format` at the repository root is authoritative. Its base style and line length
  are decided with the file in M0.
- The same clang-format major version **must** be used on Linux and Windows (TBD-06).
- Formatting **must not** be adjusted by hand against the tool; a region may be excluded
  only with `// clang-format off` / `// clang-format on` and a reason.

*Rationale:* different clang-format versions can produce different output; a single
authority avoids formatting noise in reviews.

## 6. Headers and includes

- Headers **must** be self-contained (`CG SF.11`): including a header alone must compile.
- Include what you use; do not rely on transitive includes.
- `using namespace` **must not** appear at namespace scope in a header (`CG SF.7`).
- Forward declarations **may** be used to break real dependency cycles or reduce heavy
  includes; they are not required by default.

## 7. Resource management and ownership

- Every resource (memory, file, OS handle, lock) **must** be owned by an object whose
  destructor releases it — RAII (`CG R.1`).
- Prefer the **rule of zero** (`CG C.20`): compose standard types (`std::vector`,
  `std::string`, `std::unique_ptr`) so that no special member function needs to be written.
- If a type must manage a resource directly, it **must** define or delete all of destructor,
  copy and move operations (`CG C.21`, the "rule of five"), and should be a small dedicated
  wrapper.
- Naked owning `new` and `delete` **must not** be used (`CG R.11`).
- Exclusive dynamic ownership uses `std::unique_ptr` (`CG R.20`). `std::shared_ptr` **must**
  only be used when shared lifetime is real and documented (`CG R.21`); none is expected in
  the MVP.
- Prefer values and standard containers to dynamic allocation of individual objects.

*Rationale:* deterministic destruction is C++'s main safety tool. If every resource has
exactly one owner object, leaks and double releases cannot happen on any path, including
exceptions — no `finally` is needed, unlike in C#.

## 8. Pointers, references and views

- A raw pointer `T*` or reference `T&` is **never** owning (`CG R.3`, `CG I.11`).
- Use a reference when the object must exist; use `T*` for an optional non-owning object.
- Functions that do not take part in ownership **should** take `T&`/`T*`, not smart pointers
  (`CG F.7`).
- `std::string_view` and `std::span` **should** be used for read-only parameters referring to
  character sequences or contiguous ranges (`CG SL.str.2`).
- A view **must not** outlive the data it refers to:
  - views **must not** be stored in members unless the lifetime relation is documented;
  - functions **must not** return a view into a local or temporary object;
  - views **must not** be kept across operations that may reallocate the underlying container.
- `std::string_view` is not guaranteed to be null-terminated; it **must not** be passed to C
  APIs expecting a C string.

*Rationale:* views are cheap and expressive, but a view is a pointer in disguise: a dangling
view is undefined behaviour that the compiler rarely detects. AddressSanitizer
(testing-strategy) catches many of these errors at run time.

## 9. Parameter passing and return values

- Use simple, conventional passing (`CG F.15`): cheap-to-copy types by value, others by
  reference to `const` (`CG F.16`).
- Prefer return values to output parameters (`CG F.20`); return several values with a
  `struct`.
- Move semantics are an optimisation detail: do not add `std::move` on return statements of
  local variables (it can prevent copy elision).

## 10. Const-correctness and compile-time evaluation

- Objects **should** be immutable by default (`CG Con.1`): declare locals `const` when they
  do not change.
- Member functions that do not modify observable state **must** be `const` (`CG Con.2`).
- Values computable at compile time **should** be `constexpr` (`CG Con.5`).
- Prefer compile-time checks (`static_assert`, concepts) to run-time checks when possible
  (`CG P.5`).
- Do not return by `const` value; do not add `const` to by-value parameters in declarations.

*Rationale:* `const` documents intent and lets the compiler reject accidental changes;
`constexpr` and `static_assert` move errors from run time to build time.

## 11. Classes and enumerations

- Use `struct` when data members can vary independently and `class` when there is an
  invariant to protect (`CG C.2`).
- Single-argument constructors **must** be `explicit` unless an implicit conversion is
  intended and documented (`CG C.46`).
- Prefer default member initializers (`CG C.48`); every object **must** be initialised
  (`CG ES.20`).
- Use `enum class`, not plain `enum` (`CG Enum.3`).
- Inheritance and virtual functions are introduced only for a real runtime variation
  (ADR-0003); a class with virtual functions **must** have a public virtual or protected
  non-virtual destructor.

## 12. Error handling

This section applies [ADR-0004](decisions/0004-error-and-capability-reporting.md).

- Expected outcomes are values: `Capability<T>` for inspected items, validation error lists
  for user input, run outcomes, format errors for files.
- Functions returning a status, capability, outcome or validation result **must** be
  `[[nodiscard]]`.
  *Rationale:* the compiler then warns if a caller ignores the result, which enforces
  "never swallow errors" (NFR-016).
- Exceptions signal that a function cannot perform its task (`CG E.2`) and are used for
  error handling only (`CG E.3`). Use standard exception types or types derived from them.
- Exceptions are caught **only** at the top of each application, with
  `catch (const std::exception&)`, reported with a message and mapped to the internal-error
  exit status. `catch (...)` **must not** be used.
  *Rationale:* an unknown exception type then terminates the program loudly instead of being
  silently absorbed.
- `noexcept` is used where exiting through an exception is impossible or unacceptable
  (`CG E.12`): move operations, `swap`, and functions with a genuine guarantee. It **must
  not** be added to functions by default.
- No exception may cross a foreign ABI boundary if one is introduced.
- **Assertions:** `assert` (from `<cassert>`) checks internal invariants and programming
  errors; it is compiled out when `NDEBUG` is defined (CMake's default Release
  configuration). Validation of external input (arguments, files, OS data) **must** always be
  active and **must not** rely on `assert`.

## 13. Types, units and conversions

### 13.1 Integer types

- Use fixed-width types (`std::uint32_t`, `std::uint64_t`…) for hardware registers and binary
  formats (CPUID registers are `std::uint32_t`).
- Use `std::size_t` for sizes and indices that interact with standard containers.
- Use signed types for arithmetic that may produce negative values (`CG ES.102`); do not use
  `unsigned` merely to express "non-negative" (`CG ES.106`).
- Do not mix signed and unsigned arithmetic (`CG ES.100`). Compare values of different
  signedness with `std::cmp_less`, `std::cmp_equal`… (C++20). Use `std::ssize` (C++20) when a
  signed size is needed.
- **Never use `long`** for sizes or values that must be 64-bit: it is 32-bit on Windows
  (LLP64) and 64-bit on Linux (LP64).

### 13.2 Conversions

- Narrowing conversions **must not** be implicit (`CG ES.46`). Prefer brace initialisation,
  which rejects narrowing at compile time.
- Casts **must** be named casts (`static_cast`…) (`CG ES.49`); C-style casts are forbidden
  (enforced by `-Wold-style-cast`).
- A conversion that may lose information at a boundary (for example, a parsed `std::uint64_t`
  to `std::size_t`) **must** be checked, for example with `std::in_range<To>(value)` (C++20),
  and fail explicitly.
- Arithmetic on externally provided sizes (for example sieve size × element size) **must**
  check for overflow before computing.

*Rationale:* implicit conversions between integer types are a classic source of silent
bugs. `-Wconversion` and `-Wsign-conversion` make them visible; the C++20 comparison
helpers make correct comparisons easy.

### 13.3 Units and time

- Durations **must** use `std::chrono` duration types. `.count()` is called only at a
  boundary (formatting, serialisation) where the unit is explicit.
- Elapsed time uses `std::chrono::steady_clock` (monotonic); wall-clock timestamps (UTC) use
  `std::chrono::system_clock`. The two **must not** be mixed.
- Byte counts use the project's `ByteCount` type. Other dedicated unit types are introduced
  only where confusion is plausible.
- Display units follow NFR-001: binary prefixes (KiB, MiB, GiB) for memory sizes, SI prefixes
  for rates and frequencies.

### 13.4 Floating point

- `double` is the default floating-point type.
- `-ffast-math`, `/fp:fast` and similar options **must not** be used without an ADR
  documenting the numerical consequences.
- Floating-point comparisons in tests use documented tolerances (no floating point is
  expected in the MVP workload).

## 14. Concurrency

### 14.1 MVP

This section applies [ADR-0005](decisions/0005-mvp-threading-and-cancellation.md).

- No thread is created in the MVP.
- The interrupt handler **must** only store to a `std::atomic<bool>` whose lock-freedom is
  checked with `static_assert(std::atomic<bool>::is_always_lock_free)`.
  *Rationale:* in a signal handler, calling library functions is undefined behaviour except
  for plain lock-free atomic operations and a short list of signal-safe functions; even
  memory allocation is not signal-safe.
- That flag is the only permitted process-wide mutable variable, confined to one CLI file.

### 14.2 When threads are introduced (new ADR required)

- Avoid data races (`CG CP.2`); document every piece of shared state, who owns it and how it
  is synchronised.
- Use `std::jthread` and `std::stop_token` (C++20) rather than `std::thread`; never
  `detach()` a thread (`CG CP.26`).
- Use RAII locks (`std::scoped_lock`, `std::unique_lock`); never call `lock()`/`unlock()`
  manually.
- `volatile` **must not** be used for synchronisation (`CG CP.8`).
- Atomics use the default sequentially consistent ordering unless a weaker ordering is
  justified and documented.
- ThreadSanitizer runs become mandatory for code with threads (testing-strategy).
- GUI code never blocks the GUI thread and never updates widgets from a worker thread.

## 15. Portability

- OS-specific code lives only in `hwlab_platform` source files selected by CMake (ADR-0003);
  no `#ifdef` on operating systems elsewhere.
- Compiler-specific intrinsics (CPUID, `xgetbv`) live only in `libs/platform/src/x86/`.
- Windows APIs use UTF-16 (`wchar_t` is 16-bit on Windows, 32-bit on Linux). Conversion to
  UTF-8 `std::string` happens at the platform boundary; the rest of the code uses UTF-8.
- MSVC compiles with `/utf-8` so that source and execution character sets are UTF-8.
- File paths use `std::filesystem::path`.
- Line endings are controlled by `.gitattributes`; test fixtures are kept byte-exact.
- Code **must** build without warnings with GCC and Clang on Linux and MSVC on Windows;
  only a native build on each OS validates portability.

## 16. Compiler warning policy

### 16.1 Principles

- Warnings are defects to fix, not noise to hide. Committed code **must** build with zero
  warnings on every supported compiler.
- Warnings are applied to project targets only, never to third-party targets.
- Third-party headers are treated as external/system headers so their warnings do not hide
  ours. Project headers are never treated as external (section 4).
- Each flag below was checked against the locally installed GCC 13.3 and Clang 18.1 on
  2026-12-22. MSVC flags are taken from Microsoft documentation and **must** be verified on
  Windows (TBD-06).

### 16.2 Baseline flags

| Compiler | Baseline |
|---|---|
| GCC and Clang | `-Wall -Wextra -Wpedantic -Wconversion -Wsign-conversion -Wshadow -Wold-style-cast -Wnon-virtual-dtor -Woverloaded-virtual -Wcast-align -Wformat=2 -Wimplicit-fallthrough -Wdouble-promotion` |
| GCC only | `-Wduplicated-cond -Wduplicated-branches -Wlogical-op` (Clang 18 rejects these) |
| MSVC | `/W4 /permissive- /utf-8 /Zc:__cplusplus` |

Notes:

- With GCC, `-Wconversion` does **not** enable `-Wsign-conversion` for C++ (checked locally),
  so both are listed.
- `/permissive-` enforces standards conformance; `/Zc:__cplusplus` makes `__cplusplus` report
  the real standard (MSVC reports `199711L` by default).
- **Candidates** evaluated case by case in M0, then added only with a recorded reason: GCC
  `-Wnull-dereference`, `-Wuseless-cast`; Clang `-Wshadow-all`, `-Wcomma`, `-Wextra-semi`,
  `-Wimplicit-int-conversion` (all accepted by Clang 18); MSVC off-by-default warnings enabled
  individually with `/w1nnnn` or `/w4nnnn`.
- **Not used:** Clang `-Weverything` (Clang's manual: "we generally don't recommend using
  it"); MSVC `/Wall`, which enables every off-by-default warning — individual warnings are
  enabled instead.
- MSVC: `/external:anglebrackets` **must not** be used, because it would make any
  angle-bracket include external. Third-party include directories are marked `SYSTEM` in
  CMake; how CMake maps this to MSVC's `/external` options is verified in M0.

### 16.3 Warnings as errors

- Warnings-as-errors is enabled through `CMAKE_COMPILE_WARNING_AS_ERROR` (CMake ≥ 3.24) in CI
  presets and in a dedicated local preset; it is **never** hard-coded in a `CMakeLists.txt`.
  *Rationale:* a newer compiler may introduce new warnings; hard-coded `-Werror` would break
  builds for users, while presets keep the policy explicit and overridable
  (`cmake --compile-no-warning-as-error`).
- Rule: zero warnings before every commit, whichever preset is used locally.
- Sanitizer presets do not enable warnings-as-errors (GCC's documentation recommends against
  combining `-Werror` with sanitizers); their warnings are still covered by the normal presets.

### 16.4 Suppression

- A warning **may** be suppressed only locally, in the narrowest scope (a single line, or a
  `#pragma ... push`/`pop` region), with a comment explaining why the code is correct.
- Global disabling of a warning requires an update of this document with the reason.
- Suppressing a warning to make CI pass, without fixing or justifying it, is forbidden.

## 17. Static analysis

- clang-tidy runs with a curated set from these families: `bugprone-*`,
  `cppcoreguidelines-*`, `modernize-*`, `performance-*`, `portability-*`, `concurrency-*` and
  selected `readability-*` checks (all available in clang-tidy 18).
- Every disabled check in `.clang-tidy` carries a comment with the reason.
- Size and complexity checks (`readability-function-size`,
  `readability-function-cognitive-complexity`) and magic-number checks
  (`readability-magic-numbers`, `cppcoreguidelines-avoid-magic-numbers`) **must not** block
  integration; they may be run for information.
- clang-tidy findings on the enabled set block CI on Linux (Clang 18).
- A finding may be suppressed locally with `// NOLINT(check-name)` plus a reason; a bare
  `NOLINT` without a check name is not allowed.

## 18. CMake

- Use target-based commands only: `target_sources`, `target_include_directories`,
  `target_compile_features`, `target_compile_options`, `target_link_libraries`, with explicit
  `PRIVATE`, `PUBLIC` or `INTERFACE` scope.
  *Rationale:* scope expresses what a consumer of a target inherits: `PRIVATE` is for the
  target's own build, `INTERFACE` for consumers only, `PUBLIC` for both. Global commands
  (`include_directories`, `add_definitions`, editing `CMAKE_CXX_FLAGS`) leak settings into
  every target, including third-party code.
- Require C++20 with `target_compile_features(<target> PUBLIC cxx_std_20)` and set
  `CXX_EXTENSIONS OFF`.
- List source files explicitly; `file(GLOB)` **must not** be used for sources (CMake: "We do
  not recommend using GLOB to collect a list of source files").
- Every library has a namespaced alias (`hwlab::core`), and consumers link to the alias.
- Toolchain choices, build types and warnings-as-errors are expressed in
  `CMakePresets.json`; `CMakeUserPresets.json` stays local and out of version control.
- No absolute machine paths in committed files; generated files go to the build directory.
- The minimum CMake version is set after verification on both operating systems (TBD-06).

## 19. Dependencies

This section applies [ADR-0007](decisions/0007-mvp-third-party-dependencies.md).

- No runtime dependency beyond the C++ standard library and OS SDKs.
- GoogleTest is acquired with `FetchContent`, pinned to an immutable reference (a commit hash
  rather than a branch or tag name, as CMake's documentation advises, or an archive with a
  verified hash); the exact method is fixed in M0.
- Any new dependency requires an ADR covering necessity, alternatives, version pinning,
  license, platform support and maintenance cost.

## 20. Comments and documentation

- Comments and identifiers are in English.
- Comments explain *why*, not *what*. Public declarations document preconditions, units,
  lifetime requirements of views and pointers, error behaviour, and thread-safety where
  relevant.
- Each test states the requirement it verifies (testing-strategy).
- Documentation affected by a change is updated in the same change, or explicitly listed as
  pending.

## 21. Code review

Every change is reviewed by the owner before integration; automated reviews may assist but
do not replace that review. Changes stay small enough to be understood in one sitting.

Review checklist:

- [ ] The change is within the agreed scope and traces to requirements or an issue.
- [ ] Tests cover the new behaviour, its edge cases and its failure paths.
- [ ] Ownership and lifetimes are clear; no dangling views; RAII for every resource.
- [ ] Errors are handled according to ADR-0004; nothing is swallowed; `[[nodiscard]]` where
      relevant.
- [ ] Units are explicit; conversions are checked; no signed/unsigned mixing.
- [ ] OS-specific code is confined to `hwlab_platform`; no OS headers in the core.
- [ ] Zero compiler warnings; clang-format and clang-tidy clean; any suppression justified.
- [ ] For measurement code: timing boundary, verification and observable result respected.
- [ ] Documentation and comments are updated.
- [ ] Verification actually performed is reported, including what was not run and on which
      OS.

## 22. Deviations

- A local deviation is marked in code with a comment naming the rule and the reason, for
  example `// Deviation from CG ES.49: <reason>`.
- A project-wide deviation requires an update of this document; a significant one requires an
  ADR.
- The deliberate deviation from `CG SF.8` (`#pragma once`) is recorded in section 4.

## 23. References

Status: **[V]** page read and the cited content confirmed; **[P]** page read, but the cited
detail was not confirmed verbatim; **[L]** confirmed against the locally installed tool;
**[U]** not verified. All verifications were made on 2026-12-22.

| Reference | Status | Notes |
|---|---|---|
| [C++ Core Guidelines](https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines) | [V] / [P] | Version dated 2026-06-14. All rule IDs cited were located. Titles of F.7, F.15, F.16, F.20, Enum.3, ES.46, ES.49, C.46, C.48 and CP.26 were seen only in the rule summary lists [P]; this document paraphrases them. Per-rule anchors are lowercase (for example `#rr-raii`, `#rs-guards`). |
| [GCC Warning Options](https://gcc.gnu.org/onlinedocs/gcc/Warning-Options.html) | [V] / [L] | `-Wall`, `-Wextra`, `-Wpedantic`, `-Wformat=2`, `-Wimplicit-fallthrough`, `-Wdouble-promotion`, `-Wlogical-op`, `-Werror` confirmed on the page; all baseline flags accepted by GCC 13.3 [L]. |
| [GCC C++ Dialect Options](https://gcc.gnu.org/onlinedocs/gcc/C_002b_002b-Dialect-Options.html) | [V] | `-Wold-style-cast`, `-Wnon-virtual-dtor`, `-Woverloaded-virtual`. |
| [GCC Instrumentation Options](https://gcc.gnu.org/onlinedocs/gcc/Instrumentation-Options.html) | [V] | Sanitizer options and combination limits; recommendation against `-Werror` with sanitizers. |
| [Clang diagnostic flags](https://clang.llvm.org/docs/DiagnosticsReference.html) | [P] / [L] | Page too large to confirm each flag; flag acceptance checked with Clang 18.1 [L]. |
| [Clang User's Manual](https://clang.llvm.org/docs/UsersManual.html) | [V] | Recommendation against `-Weverything`. |
| [Clang-Tidy](https://clang.llvm.org/extra/clang-tidy/) | [V] / [P] / [L] | Check families confirmed [V] and listed by clang-tidy 18 [L]; `NOLINT(check)` syntax seen only in a summary [P]. |
| [ClangFormat](https://clang.llvm.org/docs/ClangFormat.html), [Style options](https://clang.llvm.org/docs/ClangFormatStyleOptions.html) | [V] | `BasedOnStyle` values include LLVM, Google, Microsoft. |
| [MSVC warning level options](https://learn.microsoft.com/en-us/cpp/build/reference/compiler-option-warning-level) | [V] | `/W4`, `/Wall`, `/WX`, `/w1nnnn`. |
| [MSVC `/permissive-`](https://learn.microsoft.com/en-us/cpp/build/reference/permissive-standards-conformance) | [V] | |
| [MSVC `/external`](https://learn.microsoft.com/en-us/cpp/build/reference/external-external-headers-diagnostics) | [V] | `/external:W0`, `/external:anglebrackets`. |
| [MSVC `/utf-8`](https://learn.microsoft.com/en-us/cpp/build/reference/utf-8-set-source-and-executable-character-sets-to-utf-8) | [V] | |
| [MSVC `/Zc:__cplusplus`](https://learn.microsoft.com/en-us/cpp/build/reference/zc-cplusplus) | [V] | Default value `199711L`. |
| [MSVC data type ranges](https://learn.microsoft.com/en-us/cpp/cpp/data-type-ranges) | [V] | `long` is 4 bytes. |
| [MSVC `signal`](https://learn.microsoft.com/en-us/cpp/c-runtime-library/reference/signal) | [V] | SIGINT handled in a new thread on Win32. |
| [CMake `target_compile_features`](https://cmake.org/cmake/help/latest/command/target_compile_features.html) | [V] / [L] | `cxx_std_20` confirmed in CMake 3.28.3's own documentation (`cmake --help-property CMAKE_CXX_KNOWN_FEATURES`) [L]. |
| [CMake `CXX_EXTENSIONS`](https://cmake.org/cmake/help/latest/prop_tgt/CXX_EXTENSIONS.html) | [V] | ON by default. |
| [CMake `CMAKE_COMPILE_WARNING_AS_ERROR`](https://cmake.org/cmake/help/latest/variable/CMAKE_COMPILE_WARNING_AS_ERROR.html) | [V] / [L] | Added in 3.24; `--compile-no-warning-as-error` present in CMake 3.28.3 [L]. |
| [CMake `file`](https://cmake.org/cmake/help/latest/command/file.html) | [V] | Note against `GLOB` for sources. |
| [CMake presets](https://cmake.org/cmake/help/latest/manual/cmake-presets.7.html) | [P] | Page read partially. |
| [CMake `FetchContent`](https://cmake.org/cmake/help/latest/module/FetchContent.html) | [V] / [P] | Advice to use a hash for `GIT_TAG` [V]; `URL_HASH` seen only in an example [P]. |
| [cppreference: `std::cmp_less`…](https://en.cppreference.com/w/cpp/utility/intcmp), [`std::in_range`](https://en.cppreference.com/w/cpp/utility/in_range), [`std::signal`](https://en.cppreference.com/w/cpp/utility/program/signal), [fundamental types](https://en.cppreference.com/w/cpp/language/types) | [V] | Secondary, non-official source. |

## Appendix A — Modern C++ features used in this project

A learning aid: features that may be new since earlier C++ experience, and how they are
used here. The standard that introduced each feature is given for orientation.

| Feature | Standard | Use in HardwareLab |
|---|---|---|
| `std::unique_ptr`, move semantics, `= default` / `= delete` | C++11 | Exclusive ownership, rule of zero/five |
| `enum class`, `constexpr`, `std::chrono`, `std::atomic` | C++11 | Statuses, compile-time constants, durations, cancellation flag |
| `std::optional`, `std::variant`, `std::string_view` | C++17 | Optional values, value-or-status types, read-only string parameters |
| `[[nodiscard]]`, structured bindings, `if constexpr`, `std::filesystem` | C++17 | Unignorable results, multiple return values, paths |
| Concepts and `requires` | C++20 | Constraining the measurement runner's workload type (architecture, section 11) |
| `std::span` | C++20 | Read-only views of contiguous data |
| `std::cmp_less`…, `std::in_range`, `std::ssize` | C++20 | Safe integer comparisons and conversions |
| Designated initializers | C++20 | Readable initialisation of plain `struct`s |
| `std::jthread`, `std::stop_token` | C++20 | Future worker threads (not in the MVP) |
| `std::format` | C++20 | Candidate for text output; availability on all three toolchains to verify in M0 |
