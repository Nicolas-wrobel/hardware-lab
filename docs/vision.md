# HardwareLab — Vision

| | |
|---|---|
| Status | Accepted by the owner on 2026-12-22 |
| Last updated | 2026-12-22 |
| Related | [requirements.md](requirements.md) |

## 1. Purpose

HardwareLab is a local, read-only laboratory for inspecting, measuring and analysing
the performance of the owner's own PCs.

It is also a learning project. Building it is how the owner rebuilds practical expertise
in modern C++, native operating system APIs, CPU architecture, measurement methodology
and, later, concurrency and numerical computing. When feature count and learning value
conflict, correctness, safety and understanding take priority.

## 2. Problem statement

Many hardware utilities report a single score or a list of values without stating:

- what quantity was measured, in which unit, and over which timing boundary;
- whether the computed result was verified as correct;
- which build, compiler, operating system and parameters produced the number;
- how much the measurement varied between repetitions;
- whether a missing value is unavailable, unsupported, forbidden or simply failed.

Without this context, a number cannot be trusted, reproduced or compared meaningfully.

## 3. Value proposition

HardwareLab favours **credible, explainable results** over impressive numbers:

- every quantity carries an explicit unit;
- every benchmark result is verified for correctness before any performance figure is
  presented as valid;
- every result records the context needed to reproduce it;
- raw samples are retained and dispersion is reported alongside central tendency;
- missing capabilities are reported explicitly, never replaced by zero or a guess;
- each benchmark documents what it measures and what can distort it.

## 4. Users

**Primary and only user (current scope):** the owner, acting both as a technical user
diagnosing and measuring their own Linux and Windows machines and as a learner studying
how such measurements work.

HardwareLab is not currently intended for distribution to, or use by, other people.
Multi-user scenarios are out of scope until explicitly reconsidered.

## 5. Use cases

| ID | Use case |
|---|---|
| UC-01 | Inspect the machine (operating system, CPU, memory, HardwareLab build) and see, for each item, whether it is available and, if not, why. |
| UC-02 | Run a short, bounded, deterministic CPU benchmark whose result is verified, and obtain a summary with dispersion and raw samples. |
| UC-03 | Re-run a benchmark with the same parameters to check whether a measurement is reproducible. |
| UC-04 | Save a result to a local file and consult it later from the command line. |
| UC-05 | Read a benchmark's documentation to understand exactly what it measures, its timing boundary, its verification and its known confounders. |
| UC-06 | *(Future)* Compare two runs on the same machine, for example on mains power versus battery, or before and after a system update. |

## 6. Learning objectives

Building the MVP should exercise and consolidate:

- modern C++20: RAII, value semantics, const-correctness, explicit error handling;
- native APIs on Linux (for example `/proc`, `sysfs`, `uname`) and on Windows (Win32);
- x86-64 CPU identification through the `CPUID` instruction, and the distinction between
  features a CPU reports and features the operating system enables;
- measurement methodology: monotonic clocks, timing boundaries, warm-up, repetitions,
  dispersion and confounders;
- the effect of compiler optimisation on benchmarks, including inspection of generated
  assembly;
- testing with fixtures and fakes instead of specific hardware;
- cross-platform builds with CMake for GCC, Clang and MSVC.

Later evolutions extend this to concurrency, the memory hierarchy, SIMD and numerical
computing.

## 7. Scope principles

- **Initial targets:** Ubuntu 24.04 and Windows 11, both x86-64. Other operating systems
  and architectures are future possibilities, not supported targets.
- **Progressive hardware compatibility:** support for hardware details grows over time.
  No universal coverage of CPUs, sensors or devices is promised.
- **Explicit degradation:** when a capability is missing, HardwareLab reports it as
  unavailable, permission denied, unsupported or failed, and continues where it safely
  can.
- **Local and read-only by default:** ordinary user permissions, no network access, no
  account, no telemetry, no changes to hardware or system configuration.
- **Command line first:** the MVP is fully usable from a CLI. A graphical interface is
  an evolution, not a prerequisite.

## 8. Minimum viable product (MVP)

The MVP consists of:

1. **System inspection:** operating system, CPU identity, logical processor count,
   physical memory, and HardwareLab's own build information, each with an explicit
   availability status.
2. **One deterministic, verified CPU benchmark:** a single-threaded prime sieve whose
   result is verified against independent reference values.
3. **Results through the CLI:** human-readable output with units, and saving to a simple,
   documented local file that can be displayed again later.

The MVP is considered achieved when, on the owner's Ubuntu 24.04 and Windows 11 machines,
each validated natively:

- inspection runs as an ordinary user and reports every item with a status;
- the benchmark produces a verified result, retains raw samples and reports dispersion;
- results record the metadata required for reproducibility;
- an interrupted run stops cleanly and is reported as cancelled;
- the acceptance criteria of all *Must* requirements in
  [requirements.md](requirements.md) are met.

## 9. Future evolutions

These are themes, not commitments. None has a schedule. Each will receive requirements
when it is planned.

- **Multi-threaded benchmarks:** scaling across cores, with explicit thread ownership,
  synchronisation and cancellation.
- **Monitoring:** reading sensors such as temperatures and frequencies where the operating
  system exposes them, with monitoring overhead documented.
- **Desktop interface:** a Qt 6 Widgets client built on the same core as the CLI,
  introduced after the first validated benchmark.
- **Memory benchmarks:** latency and bandwidth across the memory hierarchy.
- **Analysis:** comparison of runs, result history, richer statistics, and possibly a
  more structured result format or local storage.
- **Stability testing:** bounded stress workloads with explicit limitations; a passed
  stress test never proves complete system stability.
- **Scientific computing:** numerical kernels, floating-point precision analysis, SIMD
  variants after scalar references, and possibly GPU computing.
- **Richer hardware details:** physical core topology, cache hierarchy and further CPU
  features, as understanding of these areas grows.

## 10. Non-goals

- Changing clocks, voltages, fan settings, firmware, BIOS, model-specific registers (MSRs)
  or any device register.
- Custom kernel drivers, bypassing operating system protections, or privilege escalation.
- Cloud services, accounts, telemetry or mandatory network access.
- Cross-machine leaderboards or a single synthetic "score".
- Game benchmarking.
- Fleet or enterprise hardware management.
- Use by multiple people or distribution to third parties (current scope).
- Support for macOS, ARM or other architectures in the initial scope.
- Proving that a system is completely stable.
