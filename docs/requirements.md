# HardwareLab — Requirements

| | |
|---|---|
| Status | Accepted by the owner on 2026-12-22 |
| Last updated | 2026-12-23 |
| Scope | Minimum viable product (MVP) |
| Related | [vision.md](vision.md) |

## 1. Introduction

This document specifies the requirements of the HardwareLab MVP described in
[vision.md](vision.md). It states *what* the product must do and the qualities it must
have. It does not prescribe architecture or implementation.

Future evolutions (monitoring, desktop interface, memory benchmarks, analysis, stability
testing, scientific computing, multi-threading) are listed as themes in the vision. They
receive requirements only when they are planned.

## 2. Conventions

### 2.1 Identifiers

- Functional requirements use `FR-xxx`; non-functional requirements use `NFR-xxx`.
- Functional identifier ranges:
  - `FR-0xx` — command-line interface;
  - `FR-1xx` — system inspection;
  - `FR-2xx` — benchmark execution;
  - `FR-3xx` — results.
- Identifiers are stable. They are never renumbered or reused. A requirement that is
  abandoned keeps its identifier and is marked *Withdrawn*.

### 2.2 Priorities (MoSCoW)

| Priority | Meaning |
|---|---|
| Must | Required for the MVP to be considered achieved. |
| Should | Expected in the MVP; may be deferred with an explicit, documented reason. |
| Could | Desirable; not required for the MVP. |

### 2.3 Verification methods

| Code | Method |
|---|---|
| T | Automated test. |
| I | Inspection (review of code, documentation or configuration). |
| D | Demonstration on a real target system, run natively on each operating system. |
| A | Analysis (for example, inspection of generated assembly or of measured data). |

A requirement verified by demonstration is only verified for the operating system on
which the demonstration actually ran. A Linux run never verifies Windows behaviour.

### 2.4 Placeholders

`TBD-xx` marks a quantitative objective that is deliberately not yet fixed. Section 6
lists each one and how it will be determined. No arbitrary threshold is set in advance.

## 3. Definitions

| Term | Definition |
|---|---|
| Capability status | The outcome of trying to obtain an item of information. One of: `available`, `unavailable`, `permission_denied`, `unsupported`, `failed`. |
| `available` | The value was obtained. |
| `unavailable` | The platform or hardware does not expose this item on this system. |
| `permission_denied` | The item exists but cannot be read with the current user's permissions. |
| `unsupported` | HardwareLab does not (yet) implement reading this item on this platform. |
| `failed` | An attempt was made and an error occurred. |
| Workload | The computation whose execution time is measured. |
| Run | One complete execution of a benchmark: setup, warm-up, repetitions, verification and reporting. |
| Warm-up | Executions of the workload performed before measurement and excluded from results. |
| Repetition | One measured execution of the workload. |
| Sample | The elapsed time recorded for one repetition. |
| Timing boundary | The exact set of operations included between the start and end of a sample. |
| Benchmark sheet | A document describing one benchmark: measured quantity, unit, workload, parameters, timing boundary, verification, summary statistics and known confounders. |

## 4. Functional requirements

### 4.1 Command-line interface

#### FR-001 — Command-line entry point

- **Priority:** Must
- **Statement:** HardwareLab shall provide a command-line executable (file name
  `hardwarelab`, see D-04) exposing distinct commands to inspect the system, list available
  benchmarks, run a benchmark and display a saved result.
- **Acceptance:** each command is described in the built-in help output; an unknown
  command produces an explanatory message and a non-zero exit status.
- **Verification:** T

#### FR-002 — Documented exit statuses

- **Priority:** Must
- **Statement:** The executable shall return distinct, documented exit statuses for at
  least: success, usage error, benchmark verification failure, cancellation and internal
  error.
- **Acceptance:** each documented status is produced by its corresponding situation.
- **Verification:** T

#### FR-003 — Non-interactive operation

- **Priority:** Should
- **Statement:** All commands shall run without interactive prompts, so that they can be
  used from scripts.
- **Acceptance:** every command completes with standard input closed.
- **Verification:** T

### 4.2 System inspection

Every item in this section is subject to FR-110.

#### FR-101 — Operating system identification

- **Priority:** Must
- **Statement:** Inspection shall report the operating system name, version, and kernel
  version (Linux) or build number (Windows).
- **Acceptance:** each field is reported with a capability status; values match those
  shown by the operating system's own tools on the test machine.
- **Verification:** T (with fakes), D (each operating system)

#### FR-102 — CPU identification

- **Priority:** Must
- **Statement:** Inspection shall report the CPU vendor and model name.
- **Acceptance:** as FR-101.
- **Verification:** T (with fakes), D (each operating system)

#### FR-103 — Logical processor count

- **Priority:** Must
- **Statement:** Inspection shall report the number of logical processors available to
  the operating system.
- **Acceptance:** as FR-101.
- **Verification:** T (with fakes), D (each operating system)

#### FR-104 — Physical core count

- **Priority:** Should
- **Statement:** Inspection shall report the number of physical CPU cores.
- **Acceptance:** as FR-101.
- **Verification:** T (with fakes), D (each operating system)
- **Note:** priority to be revisited when this area is studied.

#### FR-105 — Instruction set extensions

- **Priority:** Should
- **Statement:** Inspection shall report which x86-64 instruction set extensions relevant
  to future benchmarks (for example the SSE, AVX and AVX-512 families) are usable,
  distinguishing support reported by the CPU from support enabled by the operating
  system.
- **Acceptance:** an extension that requires operating system support is reported as
  usable only when that support is confirmed.
- **Verification:** T (with fakes), D (each operating system)
- **Note:** priority to be revisited when this area is studied.

#### FR-106 — Physical memory

- **Priority:** Must
- **Statement:** Inspection shall report the total physical memory visible to the
  operating system.
- **Acceptance:** as FR-101, with units as required by NFR-001.
- **Verification:** T (with fakes), D (each operating system)

#### FR-107 — Cache hierarchy

- **Priority:** Could
- **Statement:** Inspection shall report the size of each CPU cache level.
- **Acceptance:** as FR-101, with units as required by NFR-001.
- **Verification:** T (with fakes), D (each operating system)
- **Note:** priority to be revisited when this area is studied.

#### FR-108 — HardwareLab build information

- **Priority:** Must
- **Statement:** Inspection shall report HardwareLab's version, source revision, build
  type, compiler name and version, and compilation flags relevant to performance.
- **Acceptance:** the information is displayed by the inspection command and recorded in
  every benchmark result.
- **Verification:** T

#### FR-110 — Explicit capability status

- **Priority:** Must
- **Statement:** Every inspected item shall carry a capability status and, when not
  `available`, a human-readable reason. No zero, empty or guessed value shall be presented
  in place of a missing value.
- **Acceptance:** for each capability status, a test using fakes shows the status and
  reason in the output, and shows that inspection continues with the remaining items.
- **Verification:** T

### 4.3 Benchmark execution

The initial MVP benchmark is a single-threaded prime sieve (Sieve of Eratosthenes). Its
exact parameters, reference values and summary statistics are defined in its benchmark
sheet (pending). The requirements below apply to it and to any later benchmark.

#### FR-201 — Benchmark catalogue

- **Priority:** Must
- **Statement:** HardwareLab shall list available benchmarks with, for each: identifier,
  version, short description, measured quantity and unit.
- **Acceptance:** the listing command shows these fields for every registered benchmark.
- **Verification:** T

#### FR-202 — Deterministic workload

- **Priority:** Must
- **Statement:** A benchmark workload shall be fully determined by its documented
  parameters, so that identical parameters produce an identical computed result on every
  supported platform and compiler.
- **Acceptance:** for a documented set of parameters, the computed result is identical
  in builds made with GCC and Clang on Linux and with MSVC on Windows.
- **Verification:** T (on each operating system and compiler)

#### FR-203 — Result verification

- **Priority:** Must
- **Statement:** Each run shall verify the computed result against an independent
  reference (published reference values or an independent reference implementation).
  If verification fails, the run shall be marked invalid, and no performance figure shall
  be presented as valid.
- **Acceptance:** a test that forces a verification failure shows an invalid run, no
  valid performance figure, and the verification-failure exit status (FR-002).
- **Verification:** T

#### FR-204 — Timing boundary and clock

- **Priority:** Must
- **Statement:** Samples shall be measured with a monotonic clock whose properties are
  documented. The timing boundary shall exclude setup, verification, output, logging and
  serialisation, and shall be documented in the benchmark sheet.
- **Acceptance:** the code matches the documented timing boundary; no output or logging
  occurs inside it.
- **Verification:** I

#### FR-205 — Warm-up and repetitions

- **Priority:** Must
- **Statement:** The number of warm-up executions and of repetitions shall be configurable
  within validated bounds, with documented defaults.
- **Acceptance:** values outside the bounds are rejected with a usage error; defaults are
  documented (values: TBD-02).
- **Verification:** T

#### FR-206 — Raw samples

- **Priority:** Must
- **Statement:** A run shall retain one raw sample per repetition, in execution order.
- **Acceptance:** the number of retained samples equals the number of repetitions.
- **Verification:** T

#### FR-207 — Summary statistics

- **Priority:** Must
- **Statement:** A run shall report the number of samples, the minimum, the median, the
  maximum, and the dispersion measure(s) defined in the benchmark sheet.
- **Acceptance:** each statistic is computed correctly on known datasets, including edge
  cases such as a single sample and an even number of samples.
- **Verification:** T

#### FR-208 — Workload size

- **Priority:** Should
- **Statement:** The workload size (for the prime sieve, the upper limit of the search
  range) shall be configurable within validated bounds.
- **Acceptance:** values outside the bounds are rejected with a usage error (bounds:
  TBD-05).
- **Verification:** T

#### FR-209 — Single-threaded execution

- **Priority:** Must
- **Statement:** MVP benchmarks shall execute their workload on a single thread, and the
  thread count shall be recorded in the result.
- **Acceptance:** the result metadata states a thread count of one.
- **Verification:** T, I

#### FR-211 — Pre-run notice

- **Priority:** Should
- **Statement:** Before executing a benchmark, HardwareLab shall display the workload
  parameters, the expected memory footprint and an upper bound on expected duration.
- **Acceptance:** the notice is shown before any warm-up starts.
- **Verification:** D

### 4.4 Results

#### FR-301 — Terminal output

- **Priority:** Must
- **Statement:** Inspection and benchmark results shall be displayed in human-readable
  form in the terminal, with every quantity accompanied by its unit.
- **Acceptance:** output tests show units for every quantity and the verification status
  of every benchmark result.
- **Verification:** T

#### FR-302 — Saved result file

- **Priority:** Must
- **Statement:** A benchmark result shall be savable to a local file chosen by the user,
  containing the metadata required by NFR-002, all raw samples, the summary statistics
  and the verification status. The file format shall be plain text, documented,
  versioned and readable without HardwareLab.
- **Acceptance:** a saved file contains every required element and matches the run that
  produced it.
- **Verification:** T
- **Note:** the MVP format is intentionally simple. A more structured format is a deferred
  decision (D-01).

#### FR-303 — Display a saved result

- **Priority:** Should
- **Statement:** HardwareLab shall display a previously saved result file from the command
  line, and shall reject an unrecognised format version with an explicit error.
- **Acceptance:** saving and displaying a result round-trips every element; an unknown
  format version and a corrupted file are each rejected with an explicit error.
- **Verification:** T

#### FR-304 — Compare two results

- **Priority:** Could
- **Statement:** HardwareLab shall compare two saved results and warn when their metadata
  differ (for example benchmark version, parameters, build type or system).
- **Acceptance:** differing metadata produce a warning naming each difference.
- **Verification:** T

#### FR-305 — Saved inspection output

- **Priority:** Should
- **Statement:** Inspection output shall be savable to a local file chosen by the user,
  including each item's capability status.
- **Acceptance:** the saved file contains every inspected item with its status.
- **Verification:** T

## 5. Non-functional requirements

### 5.1 Units and measurement integrity

#### NFR-001 — Explicit and correct units

- **Priority:** Must
- **Statement:** Every reported quantity shall state its unit. Memory sizes shall use
  binary prefixes (KiB, MiB, GiB); frequencies and rates shall use SI prefixes; durations
  shall use an explicit time unit. Unit conversions shall be correct at their boundaries.
- **Acceptance:** conversion tests cover zero, small values, prefix boundaries and the
  largest supported values without overflow or silent loss of precision.
- **Verification:** T

#### NFR-002 — Reproducibility metadata

- **Priority:** Must
- **Statement:** Every benchmark result shall record: HardwareLab version and source
  revision; build type; compiler name and version; relevant compilation flags; operating
  system and version; CPU model; benchmark identifier and version; workload parameters;
  warm-up count; repetition count; thread count; start time in UTC; and power source when
  the operating system exposes it. Any item that cannot be determined shall be recorded
  as `unknown`.
- **Acceptance:** every listed field is present in every result, either with a value or
  as `unknown`.
- **Verification:** T

#### NFR-003 — Benchmark versioning

- **Priority:** Must
- **Statement:** Any change to a benchmark's workload, parameters semantics, verification
  or timing boundary shall increment its version. Results with different benchmark
  versions shall not be presented as comparable.
- **Acceptance:** the benchmark sheet records a change history aligned with version
  numbers.
- **Verification:** I

#### NFR-004 — Representative builds

- **Priority:** Must
- **Statement:** Results produced by a non-optimised build or a build with sanitizers
  enabled shall be marked as not representative of performance.
- **Acceptance:** a result from such a build displays and records the marking.
- **Verification:** T

#### NFR-005 — Benchmark sheet

- **Priority:** Must
- **Statement:** Each benchmark shall have a benchmark sheet documenting its measured
  quantity, unit, workload, parameters and their bounds, timing boundary, verification
  method, summary statistics, and known confounders (for example frequency scaling,
  thermal and power state, background activity and, for the prime sieve, the influence of
  the memory hierarchy at large workload sizes).
- **Acceptance:** the sheet exists and covers each listed topic before the benchmark is
  considered complete.
- **Verification:** I

#### NFR-006 — No hidden manipulation of measurements

- **Priority:** Must
- **Statement:** No sample shall be discarded or altered silently. The workload's result
  shall be observable so that the compiler cannot remove the measured computation.
- **Acceptance:** code review confirms that all samples are retained; an analysis of the
  generated assembly of an optimised build, recorded in the project documentation,
  confirms that the workload is executed.
- **Verification:** I, A

### 5.2 Safety, permissions and privacy

#### NFR-007 — Read-only operation

- **Priority:** Must
- **Statement:** HardwareLab shall not write to hardware, firmware or system
  configuration. The only files it writes are those explicitly requested by the user.
- **Acceptance:** code review finds no write access outside user-requested output files.
- **Verification:** I

#### NFR-008 — Ordinary user permissions

- **Priority:** Must
- **Statement:** All MVP features shall run with ordinary user permissions. HardwareLab
  shall never request or attempt privilege elevation. An item that requires higher
  privileges shall be reported as `permission_denied`.
- **Acceptance:** all MVP commands complete as a standard user on each operating system.
- **Verification:** D (each operating system), I

#### NFR-009 — No network access

- **Priority:** Must
- **Statement:** HardwareLab shall not access the network and shall not send telemetry.
- **Acceptance:** code and dependency review finds no network access.
- **Verification:** I

#### NFR-010 — No persistent machine identifiers by default

- **Priority:** Must
- **Statement:** By default, outputs and saved files shall not contain persistent
  identifiers of the machine or user, such as serial numbers, MAC addresses, host name or
  user name.
- **Acceptance:** tests on inspection output and saved files find none of these
  identifiers.
- **Verification:** T, I

### 5.3 Portability and degradation

#### NFR-011 — Supported platforms and toolchains

- **Priority:** Must
- **Statement:** All MVP features shall be available on Ubuntu 24.04 x86-64 and Windows 11
  x86-64, built with GCC and Clang on Linux and MSVC on Windows. Behavioural differences
  between platforms shall be documented.
- **Acceptance:** the MVP is built, tested and demonstrated natively on each operating
  system. Minimum toolchain versions: TBD-06.
- **Verification:** T, D (each operating system)

#### NFR-012 — Explicit degradation

- **Priority:** Must
- **Statement:** When a benchmark's prerequisite is missing, the benchmark shall refuse to
  run and state the missing prerequisite. A missing inspection item shall not prevent the
  remaining items from being reported.
- **Acceptance:** tests with fakes show the refusal message and the continued inspection.
- **Verification:** T

### 5.4 Duration, cancellation and robustness

#### NFR-013 — Cancellation

- **Priority:** Must
- **Statement:** A user interrupt (Ctrl+C) during a benchmark run shall stop the run
  within a bounded delay (TBD-03), release its resources, report the run as cancelled and
  return the cancellation exit status. No partial result shall be presented or saved as
  complete.
- **Acceptance:** a test triggers cancellation and observes the cancelled status, the exit
  status and the absence of a complete result; a demonstration confirms Ctrl+C behaviour
  on each operating system.
- **Verification:** T, D (each operating system)

#### NFR-014 — Bounded default duration

- **Priority:** Must
- **Statement:** The default benchmark configuration shall have a documented upper bound on
  total duration (TBD-01). HardwareLab shall not apply a sustained heavy load by default.
- **Acceptance:** the bound is documented and respected by default runs on the owner's
  machines.
- **Verification:** I, D

#### NFR-015 — Robust handling of invalid input and resource failures

- **Priority:** Must
- **Statement:** Invalid arguments, out-of-range values, unwritable output paths, corrupted
  or unrecognised input files, and workload sizes that cannot be allocated shall each
  produce an explicit error message and a non-zero exit status, without a crash or
  undefined behaviour.
- **Acceptance:** a test exists for each listed case; the test suite passes under
  AddressSanitizer and UndefinedBehaviorSanitizer on Linux.
- **Verification:** T

#### NFR-016 — No swallowed errors

- **Priority:** Must
- **Statement:** Errors shall not be silently ignored. Each error message shall state what
  failed and, when known, why.
- **Acceptance:** code review finds no ignored error results; failure-path tests check the
  message content.
- **Verification:** I, T

### 5.5 Testability and maintainability

#### NFR-017 — Hardware-independent tests

- **Priority:** Must
- **Statement:** Inspection, result handling and statistics logic shall be testable without
  specific hardware or elevated privileges. Correctness tests shall not depend on timing
  thresholds.
- **Acceptance:** the automated test suite passes as a standard user on any supported
  machine and contains no timing threshold in correctness tests.
- **Verification:** I, T

#### NFR-018 — User-interface independence

- **Priority:** Must
- **Statement:** The inspection and benchmark functionality shall be usable independently of
  the command-line interface and shall not depend on Qt.
- **Acceptance:** review of build dependencies shows no dependency of this functionality on
  the CLI or on Qt.
- **Verification:** I

## 6. Quantitative objectives to be determined

| ID | Objective | How it will be determined |
|---|---|---|
| TBD-01 | Default and maximum total duration of a benchmark run | Short, bounded exploratory runs on the owner's machines, with prior approval |
| TBD-02 | Default warm-up count and repetition count | Observed dispersion on the owner's machines |
| TBD-03 | Maximum cancellation delay | Granularity of the workload; measured, then documented |
| TBD-04 | Typical run-to-run dispersion on each owner machine | Observed and documented; informative only, not a pass/fail criterion |
| TBD-05 | Bounds of the prime sieve workload size | Memory footprint, run duration and the available reference values |
| TBD-06 | Minimum versions of CMake, GCC, Clang and MSVC | **Resolved 2026-12-23:** CMake 3.28, Ninja 1.11, GCC 13.3, Clang 18.1, MSVC 19.51 — see [development.md](development.md) |

## 7. Deferred decisions

| ID | Decision | Current position |
|---|---|---|
| D-01 | Result file format | Simple, documented, versioned plain text for the MVP. A more structured format (for example JSON) or local storage may be considered later; any new dependency requires a decision record. |
| D-02 | Priority of FR-104, FR-105 and FR-107 | Kept at Should, Should and Could; to be revisited when hardware topology and CPU features are studied. |
| D-03 | Dispersion measure(s) | Defined in each benchmark sheet. |
| D-04 | Executable name | **Resolved 2026-12-23:** the product is named HardwareLab; the executable file is named `hardwarelab`. |

## 8. Traceability

| Use case | Requirements |
|---|---|
| UC-01 Inspect the machine | FR-101 to FR-108, FR-110, FR-305, NFR-008, NFR-010, NFR-012 |
| UC-02 Run a verified benchmark | FR-201 to FR-211, FR-301, NFR-001 to NFR-006, NFR-013, NFR-014 |
| UC-03 Reproduce a measurement | FR-202, FR-205, FR-208, NFR-002, NFR-003 |
| UC-04 Save and consult a result | FR-302, FR-303 |
| UC-05 Understand a benchmark | FR-201, NFR-005 |
| UC-06 Compare two runs (future) | FR-304 |
