# ADR-0005 — MVP threading and cancellation

| | |
|---|---|
| Status | Accepted |
| Date | 2026-12-22 |
| Decided by | Owner (accepted on 2026-12-22) |

## Context

MVP benchmarks run on a single thread (FR-209). A user interrupt (Ctrl+C) must stop a run
within a bounded delay, release resources and report cancellation, without presenting a
partial result as complete (NFR-013). Measurement integrity requires that nothing unrelated
to the workload runs inside the timed region (FR-204). The future desktop client will run
benchmarks on a worker thread and cancel them from the GUI thread (ADR-0002).

Inside a signal handler, the C++ standard permits only a restricted set of operations;
lock-free atomic operations are among them. Microsoft's documentation for `signal`
describes SIGINT handling on Windows as different from POSIX (a new thread is created to
handle the interrupt); this has not been verified for HardwareLab.

## Alternatives considered

1. **Atomic flag checked between executions:** the handler sets a lock-free atomic flag; the
   runner checks it between warm-up executions and repetitions. No extra thread; no check
   inside the timed region. Latency is bounded by the duration of one execution.
2. **`std::stop_token` with a worker thread:** standard cooperative cancellation vocabulary,
   integrates with `std::jthread`. Requesting a stop from a signal handler is not specified
   as signal-safe, so the CLI would need an extra thread to bridge the signal to the stop
   source.
3. **Checking cancellation inside the workload:** lower latency, but adds work inside the
   timed region and perturbs the measurement.

## Decision

- MVP: a single thread executes the whole run.
- The CLI installs a minimal interrupt handler that only stores to a lock-free
  `std::atomic<bool>`. Lock-freedom is verified at compile time.
- That flag is a process-wide variable: a documented exception to the "no global mutable
  state" rule, confined to one CLI source file.
- The core receives a small concrete cancellation token (a non-owning view of an atomic flag)
  and checks it only between executions, never inside the timed region.
- Maximum cancellation delay (TBD-03) follows from the maximum duration of one execution,
  itself limited by the workload size bounds (TBD-05).
- On Windows, the handler mechanism (`std::signal` or `SetConsoleCtrlHandler`) is chosen
  after native verification; it stays confined to the CLI.

## Consequences

- No additional thread and no synchronisation beyond one atomic flag in the MVP.
- The timed region is never perturbed by cancellation checks.
- The core holds no shared mutable state, so it can be called from a worker thread later.
- The same token type can be set from a GUI thread in the future desktop client. Migration to
  `std::stop_token` remains possible through a new ADR if worker threads make it preferable.
- Multi-threaded benchmarks will require a separate ADR on ownership, synchronisation and
  per-thread cancellation.
