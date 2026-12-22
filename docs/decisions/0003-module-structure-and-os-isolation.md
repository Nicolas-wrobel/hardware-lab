# ADR-0003 — Module structure and OS isolation

| | |
|---|---|
| Status | Accepted |
| Date | 2026-12-22 |
| Decided by | Owner (accepted on 2026-12-22) |

## Context

The MVP needs portable logic (domain types, measurement protocol, statistics, result
format) and OS-specific code (reading OS, CPU and memory information on Linux and Windows).
The repository instructions require isolating OS APIs behind narrow boundaries, avoiding
empty modules and introducing interfaces only for real variation or testability. Inspection
logic must be testable without specific hardware (NFR-017). A future desktop client will
need the same inspection features as the CLI.

## Alternatives considered

### Granularity

1. **One library with preprocessor conditionals:** simplest build, but OS headers leak into
   portable code and the boundary is not enforced by the build.
2. **Two libraries, portable core and platform:** the build enforces that the core has no OS
   dependency; inspection is reusable by both clients.
3. **Many fine-grained libraries** (inspection, benchmark, statistics, report…): clearer in
   theory, but several would be nearly empty in the MVP.

### OS variation mechanism

1. **Preprocessor conditionals inside shared files:** OS code mixed into common files, harder
   to read and to review.
2. **CMake source selection behind one shared header:** each OS implementation lives in its
   own files; the variation is known at compile time.
3. **Abstract interface with runtime factory:** runtime polymorphism for a variation that
   never changes at runtime.

### Testability of OS-dependent code

1. **Interfaces and mocks:** flexible, but adds abstraction layers for every read.
2. **Pure parsers and decoders behind a thin shell:** interpretation is tested with fixtures;
   the thin OS reads are covered by smoke tests and native demonstrations.
3. **Integration tests only:** depend on the specific machine; failure paths are hard to
   exercise.

### Library type

1. **Static libraries:** no export annotations, no runtime library loading concerns.
2. **Shared libraries:** on Windows they require export annotations and raise ABI questions,
   with no benefit for the MVP.

## Decision

- Two static libraries:
  - `hwlab_core`: portable, depends only on the standard library;
  - `hwlab_platform`: OS reads and the raw CPUID instruction; depends on `hwlab_core`.
- Applications (`apps/cli`, later `apps/desktop`) depend on the libraries. The core never
  calls platform; applications orchestrate.
- OS variation is implemented by CMake source selection (`src/linux/`, `src/windows/`) behind
  one shared header. Code that is x86-64 specific but OS-independent (raw CPUID) lives in
  `src/x86/`.
- Interpretation (text parsing, CPUID decoding, error mapping) is implemented as pure
  functions and tested with fixtures. No abstract interface is introduced for OS access.
- `hwlab_platform` is created only when the first OS read is implemented; M0 contains only
  `hwlab_core` and the CLI.

## Consequences

- The build prevents OS headers from reaching portable code.
- Linux-only and Windows-only files are compiled and tested only on their OS; native
  validation on both systems remains mandatory.
- Thin OS reads are not unit-tested against controlled failures; their failure paths are
  covered through the error-mapping functions and by demonstration.
- If a real runtime variation appears later (for example several sensor back ends), an
  interface may be introduced through a new ADR.
