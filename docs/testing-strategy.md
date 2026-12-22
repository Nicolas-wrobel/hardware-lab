# HardwareLab — Testing strategy

| | |
|---|---|
| Status | Accepted by the owner on 2026-12-22 |
| Last updated | 2026-12-22 |
| Related | [requirements.md](requirements.md), [architecture.md](architecture.md), [coding-standards.md](coding-standards.md) |

## 1. Purpose

This document defines how HardwareLab is verified: test categories, environments and
levels of evidence, tools, hardware data fixtures, edge cases, and how results are
reported. It implements the verification methods of [requirements.md](requirements.md):
**T** (automated test), **I** (inspection), **D** (demonstration on a real system),
**A** (analysis).

References and their verification status are listed in section 13.

## 2. Principles

1. **Correctness and performance are separate.** Tests check correctness; benchmarks
   measure performance. A test never asserts a duration, and a benchmark is never a test.
2. **Deterministic and independent.** A test gives the same result on every run, in any
   order, alone or in parallel. No test depends on another test's side effects.
3. **No hidden requirements.** Automated tests require no privileges, no network, no
   specific hardware and no timing threshold. Exceptions exist only in explicitly manual
   categories.
4. **Failure paths are first-class.** Each unavailable capability, invalid input and error
   path has a test, not only the nominal case.
5. **Evidence is reported honestly.** Each result states where it was obtained (section 4).
   A test that was not run is reported as not run.
6. **Traceability.** Each test states the requirement(s) it verifies with a comment, for
   example `// Verifies: FR-203`.

## 3. Test categories

| Category | Purpose | Runs where | Tool | CTest label | Gate |
|---|---|---|---|---|---|
| Unit | Pure functions and types in isolation | Every build, every OS | GoogleTest | `unit` | Must pass |
| Integration | Several components together, real file system | Every build, every OS | GoogleTest | `integration` | Must pass |
| CLI | The executable as a real process: exit statuses, output streams | Every build, every OS | CTest | `cli` | Must pass |
| OS contract | Our assumptions about the real OS APIs on the current host | Natively on each OS | GoogleTest | `os_contract` | Must pass; proves only the host it ran on |
| Manual hardware | Real-machine validation against OS tools | Owner's machines | Checklist + validation record | — | Demonstration (D) |
| Benchmark | Performance measurement — not a test | Optimised build, with approval | HardwareLab itself | Not in default CTest runs | Not a gate |

### 3.1 Unit tests

Scope: units and formatting, statistics, CPUID decoding, OS-format parsers, error mapping,
configuration validation, result file reading and writing (in memory), the measurement
runner driven by a fake workload, prime sieve correctness against reference values.

Rules:

- No file system access except through fixtures (section 6); no OS calls; no threads.
- The runner is tested with a fake workload that records calls and can force a
  verification failure or request cancellation. Tests assert the *sequence* of operations
  and the outcome, never elapsed time.
- Platform parsers and error-mapping functions are unit-tested on the OS where they are
  compiled (ADR-0003).

### 3.2 Integration tests

Scope: writing a result file to a temporary directory and reading it back; the complete
inspection pipeline on the host, asserting structure (each item has a valid status, a
reason when not available, units where relevant) rather than specific values.

Rules:

- Temporary files live in a per-test directory created and removed by an RAII helper.
- No test writes outside its temporary directory.

### 3.3 CLI tests

Scope: each command and its documented exit status (FR-002); `--help`; unknown commands
and options; invalid values; unwritable output path; a run with a tiny sieve size (path
coverage only, no timing); standard output versus standard error.

Rules:

- Registered with CTest `add_test`. Output is matched with `PASS_REGULAR_EXPRESSION`.
- `WILL_FAIL` only inverts pass/fail and cannot check a *specific* exit status. Checking
  exact exit statuses needs a small portable wrapper (for example a CMake script run with
  `cmake -P`); the mechanism is chosen when the CLI is implemented.

### 3.4 OS contract tests

Purpose: detect when the real OS behaves differently from what our parsers and mappings
assume — for example, a file format change, or an API that fails for an ordinary user.

Examples:

- Linux: `/etc/os-release` exists and parses; the memory source contains the expected
  field; the logical processor count is at least 1.
- Windows: the memory status call succeeds for an ordinary user; the OS version source is
  readable.
- x86-64: the maximum basic CPUID leaf is at least 1.

Rules:

- Assert only structure, validity and minimal consistency. **Never** assert a specific value
  (a model name, a memory size, a core count).
- A failure means either a bug or a broken assumption; both are investigated, never silenced.
- Passing proves the contract only on the host where the test ran (section 4).

### 3.5 Manual hardware tests

Purpose: demonstrate requirements verified by **D** on real machines — for example FR-101
to FR-107 (compare with the OS's own tools), NFR-008 (ordinary user), NFR-013 (Ctrl+C),
NFR-014 (default duration), FR-211 (pre-run notice).

Protocol:

1. Build the exact commit under test with a documented preset.
2. Run each checklist item as an ordinary user.
3. Compare HardwareLab output with the OS's own tools (Linux: `lscpu`, `/proc/meminfo`,
   `uname`; Windows: Task Manager, System Information).
4. Record a validation record (section 9).

### 3.6 Benchmarks

- The correctness of benchmark workloads is covered by unit and CLI tests.
- Performance runs are separate from CTest. They use an optimised build with recorded
  flags, run only with the owner's approval when they are long, record full metadata
  (NFR-002), and keep raw result files out of Git.
- Methods and noteworthy observations are recorded in `docs/experiments/`.
- Sanitizer and Debug builds are never performance evidence (NFR-004).

## 4. Environments and levels of evidence

Evidence from one environment never stands in for another. Every verification report states
the level at which each result was obtained.

| Level | Environment | What it demonstrates | What it does not demonstrate |
|---|---|---|---|
| L1 | Owner's Linux laptop (Ubuntu 24.04) | Linux build, tests, and demonstration on real hardware | Anything about Windows |
| L2 | Any native Windows 11 x86-64 environment, including a hosted CI runner | MSVC build, portable tests and OS contract tests on Windows | The owner's hardware, drivers, permissions or software environment |
| L3 | Owner's Windows gaming PC | Real-hardware Windows demonstration (D) | Linux; any other machine |

- Measurements from L1 and L3 are **never compared** with each other: they are different
  machines.
- Before the first L3 session, the gaming PC's hardware and software profile is recorded
  (without serial numbers or other identifiers), including potential confounders such as
  background applications, overlays and power profiles.
- A Linux-only run never validates Windows behaviour (NFR-011).

## 5. Tools

| Tool | When to use | Notes |
|---|---|---|
| GoogleTest | Unit, integration and OS contract tests | `TEST` for simple cases; `TEST_F` when tests share setup through a fixture class; value-parameterised tests (`TEST_P`) for tables of cases. GoogleMock is not used in the MVP: there are no interfaces to mock (ADR-0003). Version pinned in M0 (ADR-0007). |
| CTest | Single entry point for running every test | GoogleTest cases registered individually with `gtest_discover_tests`; categories selected with labels (`ctest -L unit`); `--output-on-failure` for diagnostics; `TIMEOUT` as a generous safety net against hangs, never as a correctness criterion. |
| AddressSanitizer + UndefinedBehaviorSanitizer | Dedicated Linux presets (GCC and Clang) running the full automated suite | Detects out-of-bounds access, use-after-free, dangling views and undefined behaviour; LeakSanitizer is enabled by default with ASan on Linux. Required before integrating changes. |
| ThreadSanitizer | Mandatory once threads exist | Cannot be combined with ASan, so it uses its own preset. Clang documents it as beta. |
| MSVC AddressSanitizer | Optional run on Windows | `/fsanitize=address`. UBSan is not supported by MSVC. |
| Valgrind | Occasional investigation on Linux, outside CI | Not used on sanitizer builds. |
| Coverage (gcov / llvm-cov) | Optional, to find untested paths | No percentage target. |
| CI | Planned; introduced through a dedicated ADR | Expected scope: Linux GCC and Clang builds (Debug, Release, sanitizers), clang-tidy and format checks, an MSVC build and tests on a hosted Windows runner (L2). CI never replaces L1 or L3. |

## 6. Fixtures for hardware data

### 6.1 Layout

```text
tests/fixtures/
├── README.md                      provenance index (one entry per fixture)
├── linux/
│   ├── os-release/ubuntu-24.04.txt
│   ├── os-release/quoted-values.txt
│   ├── meminfo/typical.txt
│   ├── meminfo/missing-memtotal.txt
│   └── meminfo/malformed.txt
└── results/
    ├── valid-v1.txt
    ├── unknown-version.txt
    └── crlf-line-endings.txt
```

These paths are examples; fixture directories are created only with their first real use.

### 6.2 Kinds of fixtures

- **Text captures** of OS sources, stored byte-exact.
- **Tables in test code** for values that are naturally numeric:
  - CPUID register sets: Intel, AMD and unknown vendors; brand strings with leading spaces;
    AVX reported by the CPU but OS support disabled; a requested leaf above the maximum.
  - Error-mapping tables: `errno` values and Win32 error codes (as plain integers) to their
    expected capability status.
- **Synthetic cases** built from documentation, for malformed and boundary inputs that real
  systems rarely produce.

### 6.3 Rules

- **Provenance:** every fixture has an entry in `tests/fixtures/README.md` stating its source
  (capture from an owner machine, or synthesised), the OS and version if captured, the date,
  and whether it was sanitised.
- **Privacy:** captures from owner machines are allowed after sanitisation and review —
  no serial numbers, MAC addresses, host names, user names or other identifiers.
- **Byte-exactness:** fixtures are excluded from line-ending conversion in `.gitattributes`
  so that Windows checkouts do not alter them; CRLF cases are dedicated fixtures.
- **Location at run time:** tests find fixtures through a path provided by the build system,
  never through an absolute path committed to the repository.
- Fixture content is data, never assumed to describe every machine: a fixture demonstrates one
  case, not universal support.

## 7. Edge cases and failure catalogue

Each area below lists the cases that tests must cover. New areas add their own list.

| Area | Cases |
|---|---|
| Units and formatting | 0; 1; 1023, 1024 and 1025 bytes; each prefix boundary; `UINT64_MAX`; rounding of displayed values |
| Statistics | One sample; even and odd sample counts (median); all samples equal; unsorted input; empty input (rejected) |
| Prime sieve | N = 0, 1, 2, 3; N itself prime; maximum bound; values outside bounds (rejected); exhaustive comparison with trial division for small N; table of published π(N) reference values; forced verification failure through the runner |
| Configuration | Zero repetitions; negative, non-numeric and overflowing values; unknown option; duplicated option; missing value |
| Result file | Full round trip; unknown format version; missing section; malformed line; duplicated key; CRLF line endings; empty file; byte-order mark; invalid UTF-8; `unknown` metadata values |
| OS parsers | Missing field; extra fields; quoted values; empty file; truncated file |
| CPUID decoding | Leaf above maximum; unknown vendor; brand string padding; extension reported but not enabled by the OS |
| Error mapping | Each documented `errno` / Win32 code; an unmapped code (→ `failed` with message) |
| Capabilities | Each capability status reported with a reason; inspection continues after a missing item |
| Cancellation | Before start; during warm-up; between repetitions; after completion; no partial result presented or saved as complete |
| Resources | Sieve footprint beyond limits detected by the pre-allocation check, without attempting the allocation; unwritable output path |
| CLI | No arguments; `--help`; every documented exit status; output on the correct stream |

## 8. Conventions

- Test files: `<unit>_test.cpp`, under `tests/<component>/`, mirroring the code structure.
- GoogleTest names use `PascalCase` without underscores, which GoogleTest reserves: test
  suite = unit under test (`ByteCountFormatting`), test = expected behaviour
  (`RejectsZeroRepetitions`).
- Each test starts with its traceability comment: `// Verifies: FR-205`.
- One behaviour per test; the test name says what is expected, not how.
- No `sleep`, no wall-clock dependence, no random input without a fixed, recorded seed.
- Assertions are never weakened to make a test pass.

## 9. Validation records

A validation record documents a manual (L1/L3) or environment-specific (L2) verification
session. Records are short, sanitised summaries; raw logs stay out of Git. Their location in
`docs/` is decided with the first record.

Fields:

- Date, HardwareLab commit, build preset and build type, compiler and version.
- Evidence level (L1, L2, L3), OS name, version and build.
- Machine profile reference (non-identifying) and relevant conditions (power source, notable
  background activity).
- Each checklist item with its result: pass, fail or not run, and any deviation observed.
- Follow-up actions.

## 10. Failure policy

- A failing test blocks integration until fixed, or until the owner explicitly decides
  otherwise with a recorded reason.
- A flaky test is never silently retried. It is investigated; a temporary quarantine requires
  an issue and the owner's decision.
- Tests are never disabled and assertions are never weakened to make CI pass.
- A sanitizer finding is treated as a defect, never suppressed without a documented reason.

## 11. Traceability between verification methods and categories

| Method in requirements | Verified through |
|---|---|
| T — automated test | Unit, integration, CLI and OS contract tests |
| D — demonstration | Manual hardware tests at L1 and L3 (and L2 where meaningful), recorded in validation records |
| I — inspection | Code review checklist (coding-standards, section 21) and documentation review |
| A — analysis | Documented analyses, for example generated-assembly inspection for NFR-006, recorded in `docs/experiments/` |

## 12. Open items

- Exact-exit-status checking mechanism for CLI tests (section 3.3).
- GoogleTest version and pinning method (M0).
- Mechanism to provide the fixture root path to tests (M0).
- CI provider and configuration (dedicated ADR).
- Windows tool versions (TBD-06) and first L3 session with the gaming PC profile.

## 13. References

Status: **[V]** page read and the cited content confirmed; **[P]** page read, but the cited
detail was not confirmed verbatim; **[L]** confirmed against the locally installed tool.
All verifications were made on 2026-12-22.

| Reference | Status | Notes |
|---|---|---|
| [GoogleTest Primer](https://google.github.io/googletest/primer.html) | [V] | `TEST`, `TEST_F` |
| [Advanced GoogleTest Topics](https://google.github.io/googletest/advanced.html) | [V] / [P] | "Value-Parameterized Tests" section confirmed; the exact `TEST_P` wording was seen only in a summary |
| [GoogleTest FAQ](https://google.github.io/googletest/faq.html) | [V] | Avoid `_` in test suite and test names |
| [GoogleTest CMake quickstart](https://google.github.io/googletest/quickstart-cmake.html) | [V] | |
| [CMake GoogleTest module](https://cmake.org/cmake/help/latest/module/GoogleTest.html) | [V] | `gtest_discover_tests` |
| [ctest(1)](https://cmake.org/cmake/help/latest/manual/ctest.1.html) | [V] | `-L` / `--label-regex`, `--output-on-failure` |
| [`PASS_REGULAR_EXPRESSION`](https://cmake.org/cmake/help/latest/prop_test/PASS_REGULAR_EXPRESSION.html), [`WILL_FAIL`](https://cmake.org/cmake/help/latest/prop_test/WILL_FAIL.html), [`LABELS`](https://cmake.org/cmake/help/latest/prop_test/LABELS.html), [`TIMEOUT`](https://cmake.org/cmake/help/latest/prop_test/TIMEOUT.html) | [V] | |
| [GCC Instrumentation Options](https://gcc.gnu.org/onlinedocs/gcc/Instrumentation-Options.html) | [V] | ASan, UBSan, TSan; TSan cannot be combined with ASan |
| [Clang AddressSanitizer](https://clang.llvm.org/docs/AddressSanitizer.html) | [V] | Leak detection on by default on Linux |
| [Clang UndefinedBehaviorSanitizer](https://clang.llvm.org/docs/UndefinedBehaviorSanitizer.html) | [V] | |
| [Clang ThreadSanitizer](https://clang.llvm.org/docs/ThreadSanitizer.html) | [V] | Documented as beta |
| [MSVC AddressSanitizer](https://learn.microsoft.com/en-us/cpp/sanitizers/asan) | [V] | `/fsanitize=address`; UBSan not supported (only mentioned as possible future work) |
| Valgrind 3.22 on the Linux host | [L] / unverified | Installation confirmed [L]; the advice not to combine it with sanitizer builds comes from general knowledge and was not verified against Valgrind documentation |
