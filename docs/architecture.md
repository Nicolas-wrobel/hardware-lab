# HardwareLab — Architecture

| | |
|---|---|
| Status | Current — backed by ADR-0001 to ADR-0007, all accepted on 2026-12-22 |
| Last updated | 2026-12-22 |
| Scope | MVP architecture and evolution path |
| Related | [vision.md](vision.md), [requirements.md](requirements.md), [decisions/](decisions/README.md) |

## 1. Purpose and status

This document describes the minimal modular architecture of the HardwareLab MVP and how it
is expected to evolve. It names components, dependency rules, data flows and key types. It
does not contain code, and the type names it uses are illustrative names for concepts, not
final APIs.

Each section carries one of two markers:

- **Confirmed** — backed by an accepted decision.
- **Proposed** — backed by a *Proposed* ADR; it may change until the owner accepts it.

| Decision | Status | Record |
|---|---|---|
| C++20, CMake, Linux and Windows x86-64 | Accepted | [ADR-0001](decisions/0001-cpp20-cmake-linux-windows.md) |
| UI-independent core; CLI and GUI as independent clients | Accepted | [ADR-0002](decisions/0002-ui-independent-core-and-clients.md) |
| Module structure and OS isolation | Accepted | [ADR-0003](decisions/0003-module-structure-and-os-isolation.md) |
| Error and capability reporting | Accepted | [ADR-0004](decisions/0004-error-and-capability-reporting.md) |
| MVP threading and cancellation | Accepted | [ADR-0005](decisions/0005-mvp-threading-and-cancellation.md) |
| MVP result file format | Accepted | [ADR-0006](decisions/0006-mvp-result-file-format.md) |
| MVP third-party dependencies | Accepted | [ADR-0007](decisions/0007-mvp-third-party-dependencies.md) |

## 2. Constraints — Confirmed

- C++20 and the standard library; CMake with Ninja; GCC and Clang on Linux, MSVC on Windows.
- Targets: Ubuntu 24.04 and Windows 11, x86-64 only.
- The portable core never depends on Qt, on a user interface, or on OS-specific headers.
- The CLI and the future desktop application are independent clients of the same core.
- Local, read-only operation with ordinary user permissions; no network access.
- MVP benchmarks are single-threaded (FR-209).
- No empty modules and no abstract interface without a demonstrated need.

## 3. Component overview — Confirmed

```mermaid
flowchart TD
    CLI["apps/cli — HardwareLab executable<br/>arguments, orchestration, text output,<br/>exit statuses, Ctrl+C handling"]
    GUI["apps/desktop — Qt 6 Widgets<br/>(future, after first validated benchmark)"]
    PLAT["hwlab_platform (static library)<br/>thin OS reads + raw CPUID instruction<br/>produces core types"]
    CORE["hwlab_core (static library, portable)<br/>domain types, capabilities, CPUID decoding,<br/>measurement runner, prime sieve, statistics,<br/>units, result file format, build information"]
    TESTS["tests (GoogleTest + CTest)"]
    OS[("OS APIs<br/>Linux: /proc, /etc/os-release, uname, sysconf<br/>Windows: Win32")]
    STD[("C++20 standard library")]
    QT[("Qt 6")]

    CLI --> PLAT
    CLI --> CORE
    GUI -.-> PLAT
    GUI -.-> CORE
    GUI -.-> QT
    PLAT --> CORE
    PLAT --> OS
    CORE --> STD
    TESTS --> CORE
    TESTS --> PLAT

    classDef future stroke-dasharray: 5 5
    class GUI,QT future
```

Arrows point from a component to what it depends on. Dashed elements are future.

## 4. Component responsibilities — Confirmed

| Component | Responsible for | Not responsible for |
|---|---|---|
| `hwlab_core` | Domain types (system report, capabilities, run configuration, results); pure decoding of CPUID register values; measurement protocol (warm-up, repetitions, timing, verification); prime sieve workload and its reference values; statistics; units and formatting; reading and writing the result file format; generated build information | OS access, console I/O, signals, process exit statuses |
| `hwlab_platform` | Thin OS reads (files, system calls, Win32); executing `cpuid` and `xgetbv`; translating OS errors (`errno`, `GetLastError`) into capability statuses; parsing OS-provided formats (for example `/etc/os-release`) | Presentation, measurement policy, benchmark logic |
| `apps/cli` | Argument parsing; orchestration of inspection and runs; text output; writing user-requested files; Ctrl+C handling; exit statuses (FR-002) | Algorithms, direct hardware access |
| `tests` | Core tests with fixtures and a fake workload; platform parser tests; platform smoke tests (valid statuses, no expected hardware values); CLI tests (exit statuses, output) | Timing thresholds in correctness tests (NFR-017) |
| `apps/desktop` (future) | GUI presentation and orchestration on top of the same libraries | Benchmark algorithms; blocking the GUI thread |

## 5. Dependency rules — Confirmed

1. `hwlab_core` depends only on the C++ standard library. No OS headers, no Qt, no console I/O.
2. `hwlab_platform` depends on `hwlab_core` (it produces core types) and on OS APIs. It never
   depends on an application or on Qt.
3. Applications depend on libraries; libraries never depend on applications.
4. `hwlab_core` never calls `hwlab_platform`. Applications orchestrate: they obtain a system
   report from platform and pass the relevant data to the core.
5. Both libraries are static (see ADR-0003).
6. OS variation is selected by CMake source lists, not by scattered preprocessor conditionals.

## 6. Data flows — Confirmed

### 6.1 Inspect

1. The CLI calls the platform inspection entry point.
2. Platform performs thin OS reads and raw CPUID queries.
3. Raw data is passed to pure parsers and decoders, which produce a `SystemReport` in which
   every field is a `Capability<T>`.
4. The CLI formats the report as text (core formatting helpers) and writes it to standard
   output and, if requested, to a file (FR-305).

### 6.2 Run a benchmark

```mermaid
sequenceDiagram
    participant U as Owner
    participant C as CLI
    participant P as platform
    participant K as core
    U->>C: HardwareLab run sieve ...
    C->>K: validate RunConfig
    K-->>C: valid, or list of configuration errors (usage exit status)
    C->>P: inspect system
    P-->>C: SystemReport
    C->>U: pre-run notice (FR-211)
    C->>K: run(config, metadata, cancellation token)
    Note over K: setup (outside timing) → warm-up →<br/>timed repetitions → verification → statistics<br/>cancellation checked between executions only
    K-->>C: RunResult (verified / verification_failed / cancelled / resource_error)
    C->>U: text output, optional result file, exit status
```

Run metadata (NFR-002) is assembled from the generated `BuildInfo`, an extract of the
`SystemReport`, the run configuration and the start time in UTC.

### 6.3 Show a saved result

The CLI reads the file, the core parser returns either a `RunResult` or an explicit format
error (unknown version, malformed line), and the CLI displays the result or the error.

## 7. Result and error types — Confirmed

Principle (ADR-0004): **expected outcomes are values; exceptional failures are exceptions.**

| Situation | Representation |
|---|---|
| A hardware or OS item is missing, forbidden, unsupported or failed | `Capability<T>`: either a value, or a `CapabilityStatus` with a human-readable reason. Never zero or a guess (FR-110). |
| Invalid user input | Validation returns a list of configuration errors as values. |
| Outcome of a run | `RunOutcome`: `verified`, `verification_failed`, `cancelled`, `resource_error`. Summary statistics exist only for `verified` runs (FR-203, NFR-013). |
| Unreadable or unrecognised result file | A format error returned as a value, with line and reason (FR-303). |
| Unexpected I/O failure, violated invariant, unforeseen allocation failure | Standard exception, caught once at the top of the CLI and mapped to the internal-error exit status with a message. |
| Process exit status | An `ExitStatus` enumeration owned by the CLI; the core has no notion of a process. |

Main domain types (illustrative names): `SystemReport`, `OsInfo`, `CpuInfo`, `MemoryInfo`,
`CpuIdRegisters`, `BuildInfo`, `BenchmarkDescriptor`, `RunConfig`, `RunMetadata`, `Sample`,
`SummaryStats`, `RunResult`.

Units (NFR-001): durations use `std::chrono` duration types (a `Sample` is a duration in
nanoseconds); byte counts use a small dedicated type wrapping an unsigned 64-bit integer, so
that sizes cannot be confused with other integers.

## 8. Hardware capability strategy — Confirmed

- **Thin shell, pure core.** Each OS read is kept minimal. Everything that interprets data —
  text parsing, CPUID bit decoding, error mapping — is a pure function tested with fixtures.
  This provides testability without abstract interfaces or mocks.
- **CMake source selection.** One shared platform header; Linux or Windows implementation
  files are selected by CMake.
- **CPUID.** CPUID is x86-64 specific but independent of the OS. The intrinsic differs by
  compiler (`<cpuid.h>` for GCC and Clang, `<intrin.h>` for MSVC). The raw instruction lives
  in platform (`src/x86/`); decoding lives in the core. An extension that needs OS support
  (for example AVX register state) is reported as usable only after checking the enabled
  state with `xgetbv` (FR-105).
- **Documented error mapping.** For example: `EACCES`/`EPERM` → `permission_denied`; an
  expected source that does not exist → `unavailable`; not implemented on this platform →
  `unsupported`; any other error → `failed` with its message. The full table is maintained
  alongside the implementation.
- **Benchmark prerequisites.** Checked before execution; a missing prerequisite causes an
  explicit refusal (NFR-012). For the prime sieve, the memory footprint is computed and
  checked against the workload bounds (TBD-05) and the reported physical memory **before**
  allocation, because Linux memory overcommit can prevent an allocation failure from being
  reported at allocation time.

## 9. Memory ownership — Confirmed

- Value semantics by default: reports and results are values built from standard types
  (`std::string`, `std::vector`, `std::optional`) and returned by value.
- The prime sieve buffer is owned by the workload object as a standard container, allocated
  during setup outside the timing boundary and reused across repetitions. The element
  representation (byte or bit per candidate) and whether reset is inside the timing boundary
  are defined in the benchmark sheet.
- Non-owning views (`std::string_view`, `std::span`) are used only as parser parameters and
  are never retained beyond the call.
- OS resources are wrapped in RAII types (for example file streams; a Windows registry handle
  wrapper if one is needed).
- No `shared_ptr` and no naked owning `new`/`delete` in the MVP.

## 10. Threading and cancellation — Confirmed

### 10.1 MVP

- A single thread runs everything (FR-209).
- Ctrl+C is handled by a minimal handler that only stores to a lock-free `std::atomic<bool>`.
  Lock-free atomic operations are among the few operations the C++ standard allows in a
  signal handler.
- That flag is necessarily a process-wide variable. It is a documented exception to the
  "no global mutable state" rule and is confined to a single CLI source file.
- The core receives a concrete cancellation token (a non-owning view of the flag) and checks
  it **between** warm-up executions and repetitions, never inside the timed region.
- Consequence: cancellation latency is at most the duration of one execution of the
  workload. Bounding the workload size (TBD-05) therefore bounds the cancellation delay
  (TBD-03).

### 10.2 Future

- The desktop application runs benchmarks on a worker `std::jthread` owned by an
  application-side controller. Results are passed by value to the GUI thread through a
  queued Qt connection. The GUI never blocks and never updates widgets from the worker.
- The same cancellation token is set from the GUI thread.
- Requirement already applicable to the MVP: the core holds no shared mutable state, so its
  functions can be called from a worker thread.
- Monitoring, when introduced, uses a dedicated sampling thread with documented overhead and
  is not active during a timed region unless end-to-end behaviour is explicitly measured.
- Multi-threaded benchmarks will require per-thread ownership, synchronisation and
  cancellation rules recorded in a new ADR.

## 11. Benchmark polymorphism — Confirmed

The measurement runner is a function template constrained by a C++20 concept describing a
workload (setup, execute, verify). The real need is testability: the measurement protocol
can be tested with a fake workload (forced verification failure, cancellation) without
virtual functions. The benchmark catalogue is a static list of descriptors. Type erasure
will be considered only when a second benchmark exists.

## 12. Repository layout — Confirmed

Tags: **[M0]** bootstrap, **[MVP]** minimum viable product, **[future]** later evolution.
Folders are created only when they receive real content.

```text
hardware-lab/
├── CMakeLists.txt                      [M0]
├── CMakePresets.json                   [M0]   Linux GCC/Clang and Windows MSVC presets
├── .clang-format  .clang-tidy          [M0]
├── cmake/                              [M0]   warnings, sanitizers, build information generation
├── docs/
│   ├── vision.md  requirements.md  architecture.md
│   ├── development.md                  [M0]
│   ├── decisions/                      ADRs
│   └── benchmarks/prime-sieve.md       [MVP]  benchmark sheet
├── libs/
│   ├── core/                           hwlab_core
│   │   ├── include/hwlab/core/         [M0]   build information, units, statistics
│   │   │                               [MVP]  capabilities, system report, CPUID decoding,
│   │   │                                      run configuration, runner, sieve, result format
│   │   └── src/
│   └── platform/                       hwlab_platform  [MVP] created with the first OS read
│       ├── include/hwlab/platform/
│       └── src/linux/  src/windows/  src/x86/
├── apps/
│   ├── cli/                            HardwareLab executable
│   │                                   [M0]   help and version  [MVP] inspect, list, run, show
│   └── desktop/                        [future] Qt 6 Widgets client
└── tests/
    ├── core/                           [M0]
    ├── platform/                       [MVP]
    └── cli/                            [MVP]
```

**M0** proves the toolchain without empty modules: CMake and presets, `hwlab_core` with real
content (build information for FR-108, units for NFR-001, statistics for FR-207) and its
tests, and a CLI offering help and version output. `hwlab_platform` appears with the first
OS read, during the MVP.

**Future additions:** further benchmarks and multi-threading in `libs/core`; sensors in
`libs/platform`; possibly a storage library for result history if a dependency is approved;
`apps/desktop`.

## 13. Evolution path

The order after the MVP is not decided; the roadmap will record it.

| Step | Content | Architectural prerequisites |
|---|---|---|
| M0 | Cross-platform build, minimal tested core, CLI help and version | Presets; Windows toolchain verification (TBD-06) |
| MVP | Inspection, verified prime sieve, CLI results | Platform library, runner, result format, cancellation |
| Basic analysis | Result comparison (FR-304), possibly a structured format | Revisit result format (D-01) |
| Multi-threading | Parallel workloads, scaling | Threading ADR, per-thread cancellation |
| Desktop | Qt 6 Widgets client | Runner off the GUI thread, shared cancellation token, results by value |
| Memory | Latency and bandwidth | Cache topology (FR-107), dedicated benchmark sheets |
| Monitoring | Sensors | Sampling thread, documented overhead |
| Scientific / SIMD | Numerical kernels, precision | Scalar references, CPU feature detection (FR-105), tolerances |
| Stability | Bounded stress workloads | Robust cancellation, thermal warnings |

## 14. Points to verify on Windows

None of the following has been verified. Each must be checked natively on Windows 11.

- Ctrl+C handling: Microsoft's documentation for `signal` describes SIGINT handling on
  Windows as different from POSIX (a new thread is created to handle the interrupt). Confirm
  the behaviour with an atomic flag, or use `SetConsoleCtrlHandler`, confined to the CLI.
- OS version: `GetVersionEx` may report a compatibility version depending on the application
  manifest. Compare alternatives (for example `RtlGetVersion` or registry values) before
  choosing.
- CPUID intrinsics: `__cpuidex` and `_xgetbv` availability and behaviour with the installed
  MSVC version.
- MSVC runtime library consistency between GoogleTest and project targets.
- Toolchain minimum versions: resolved (TBD-06), see [development.md](development.md).

## 15. Traceability — Confirmed

| Requirements | Primary component(s) |
|---|---|
| FR-001 to FR-003 | `apps/cli` |
| FR-101 to FR-107 | `hwlab_platform` (reads), `hwlab_core` (types, decoding) |
| FR-108 | `hwlab_core` (generated build information) |
| FR-110, NFR-012 | `hwlab_core` (`Capability<T>`), `hwlab_platform` (error mapping) |
| FR-201 to FR-211 | `hwlab_core` (catalogue, runner, sieve, statistics), `apps/cli` (pre-run notice) |
| FR-301, FR-305 | `apps/cli`, `hwlab_core` (formatting) |
| FR-302 to FR-304 | `hwlab_core` (result format), `apps/cli` |
| NFR-001 | `hwlab_core` (units) |
| NFR-002 to NFR-006 | `hwlab_core`, benchmark sheet |
| NFR-007 to NFR-010 | All components; enforced by review |
| NFR-011 | Build system; native validation on each OS |
| NFR-013, NFR-014 | `apps/cli` (signal handling), `hwlab_core` (runner, bounds) |
| NFR-015, NFR-016 | All components (ADR-0004) |
| NFR-017 | Pure parsers and decoders, fake workload, `tests/` |
| NFR-018 | Dependency rules (section 5) |
