# HardwareLab — Roadmap

| | |
|---|---|
| Status | Accepted by the owner on 2026-12-23 |
| Last updated | 2026-12-23 |
| Related | [vision.md](vision.md), [requirements.md](requirements.md), [architecture.md](architecture.md) |

## 1. Purpose and rules

This roadmap describes HardwareLab's milestones by **what they deliver**. It is not a
task list and not a schedule.

- **No dates or estimates.** A milestone is finished when its exit criteria are met.
- **GitHub Issues is the operational backlog.** Work items, their status and discussion
  live in GitHub Issues, grouped by one GitHub milestone per roadmap milestone. This
  document does not list issues; it links to the GitHub milestones once they exist.
- **Updates.** This document changes only when a milestone's status, scope or order
  changes. When a milestone is completed, its status, the README and the project version
  are updated together.
- **Revisable trajectory.** Milestones after V0.3 describe the current intention. Their
  order and content may change.
- **Changes** to this roadmap are the owner's decision. Adding, removing or reordering
  milestones, or changing their scope significantly, requires an ADR.
- **Exit criteria** refer to requirement identifiers and to the evidence levels L1, L2 and
  L3 defined in [testing-strategy.md](testing-strategy.md). A criterion verified only on
  Linux never counts as verified on Windows.

## 2. Overview

| Milestone | Version | Status | GitHub milestone |
|---|---|---|---|
| M0 Foundation | 0.0.x | In progress | To be created |
| V0.1 System Inspector | 0.1.0 | Planned | To be created |
| V0.2 First CPU benchmark — MVP CLI complete | 0.2.0 | Planned | — |
| V0.3 Desktop (Qt 6 Widgets) | 0.3.0 | Planned | — |
| Monitoring | — | Revisable | — |
| Memory | — | Revisable | — |
| Analysis | — | Revisable | — |
| Stability | — | Revisable | — |
| Optimisation | — | Revisable | — |
| Scientific computing | — | Revisable | — |

## 3. M0 Foundation

**Value.** HardwareLab builds and tests identically on Linux and Windows, with quality
safeguards active from the first line of code.

**Skills.** Target-based CMake and presets; per-compiler warning policies; GoogleTest and
CTest; sanitizers; clang-format and clang-tidy; first C++20 types (byte counts, sample
statistics); continuous integration.

**Dependencies.** Accepted documents; ADR-0001, ADR-0003, ADR-0007; verified toolchains
(TBD-06 resolved in [development.md](development.md)).

**Exit criteria.**

- All Linux presets configure, build and pass their tests (L1).
- All Windows presets configure, build and pass their tests from an x64 environment;
  configuring from an x86 environment fails with an explicit message (L3).
- Zero compiler warnings; formatting and clang-tidy clean; sanitizer presets pass.
- `hardwarelab --help` and `hardwarelab --version` work; exit statuses are tested
  (FR-001 and FR-002 in part, FR-003, FR-108 in part).
- Byte-count formatting (NFR-001) and basic sample statistics (FR-207 in part) are tested.
- A CI decision record is accepted and the CI runs the Linux and Windows builds and tests
  (L2).
- The commands in [development.md](development.md) are verified and no longer marked as
  planned; the README states only verified capabilities.

**Out of scope.** The platform library and any OS read; benchmarks; result files.

## 4. V0.1 System Inspector

**Value.** `hardwarelab inspect` describes the machine — operating system, CPU, logical
processors, physical memory, usable instruction set extensions and build information — and
states explicitly why any item is missing.

**Skills.** Linux interfaces (`/etc/os-release`, `uname`, `sysconf`, `/proc`) and Win32;
`CPUID` and `xgetbv`; mapping `errno` and Win32 errors to capability statuses; pure parsers
with fixtures; OS contract tests; platform isolation with CMake.

**Dependencies.** M0; ADR-0003, ADR-0004; choice of the Windows version source
(architecture, section 14).

**Exit criteria.**

- FR-101, FR-102, FR-103, FR-106, FR-108 and FR-110 verified by automated tests and by
  demonstration on L1 **and** L3.
- NFR-008, NFR-010, NFR-012, NFR-015 and NFR-016 verified for inspection.
- FR-105 delivered; FR-104 delivered or deferred with a written reason (D-02).
- One validation record per machine.

**Out of scope.** Benchmarks; saving inspection output to a file (FR-305, moved to V0.2);
cache hierarchy (FR-107, moved to the Memory milestone); sensors; graphical interface.

## 5. V0.2 First CPU benchmark — MVP CLI complete

**Value.** A verified, reproducible prime sieve benchmark with raw samples and dispersion;
results can be saved and displayed again; Ctrl+C stops a run cleanly. With V0.2, the MVP
defined in [vision.md](vision.md) is complete.

**Skills.** Measurement methodology; monotonic clocks; compiler optimisation effects and
generated-assembly inspection; C++20 concepts (generic measurement runner); signals and
cancellation; writing and parsing a versioned text format.

**Dependencies.** V0.1 (system report for run metadata); ADR-0005, ADR-0006; the prime
sieve benchmark sheet.

**Exit criteria.**

- All MVP *Must* requirements are met, including FR-201 to FR-209, FR-301, FR-302,
  NFR-001 to NFR-006, NFR-013 and NFR-014.
- TBD-01 to TBD-05 resolved from approved, bounded measurements.
- Benchmark sheet and generated-assembly analysis documented.
- FR-303 and FR-305 delivered.
- Validation on L1 and L3.

**Out of scope.** Multi-threading; result comparison (FR-304); graphical interface; other
benchmarks.

## 6. V0.3 Desktop (Qt 6 Widgets)

**Value.** The CLI features in a window: inspection, starting and cancelling the
benchmark, viewing results.

**Skills.** Qt 6 Widgets; signals and slots; event loop; worker threads (`std::jthread`);
passing results by value between threads; ThreadSanitizer.

**Dependencies.** V0.2; an ADR for the Qt dependency (version, license, installation on
each OS); an ADR for GUI threading.

**Exit criteria.**

- The GUI never blocks during a run; cancellation works.
- Results are identical to the CLI for the same configuration.
- The core is verified to have no Qt dependency (NFR-018).
- ThreadSanitizer runs clean; validation on L1 and L3.

**Out of scope.** Advanced charts; monitoring; result history.

## 7. Revisable trajectory

The following milestones keep their current order, which may change. Each receives
requirements and detailed exit criteria when it is planned.

| Milestone | Value | Skills | Dependencies | Typical exit criterion | Out of scope |
|---|---|---|---|---|---|
| Monitoring | Temperatures and frequencies where the OS exposes them | `hwmon`/`sysfs`, documented Windows APIs, sampling thread, monitoring overhead | V0.3, threading rules | Overhead measured and documented; explicit degradation when a source is missing | Kernel drivers, administrator access, vendor SDKs |
| Memory | Latency and bandwidth across the memory hierarchy | Caches, TLB, prefetching, pointer chasing | FR-107, V0.2 measurement method | Benchmark sheets and verified results | Tuning memory timings |
| Analysis | Run comparison, history, richer statistics | Robust statistics, structured format, possibly local storage | FR-304, D-01, dependency ADR if a database is used | Comparisons flag differing metadata | Claims of statistical significance without a suitable method |
| Stability | Bounded load tests with explicit limitations | Duration control, thermal observation | Monitoring, cancellation | Documented bounds and warnings | Claims of proving system stability |
| Optimisation | Multi-threaded and then SIMD variants of existing workloads | Concurrency, runtime CPU feature detection, supported fallbacks | FR-105, scalar references | Speed-ups shown by a fair, documented comparison | Unsupported performance claims |
| Scientific computing | Numerical kernels, precision analysis, possibly GPU | Floating point, tolerances, reference implementations | V0.2 method, Optimisation | Results validated against references with justified tolerances | Fast-math options without an ADR |
