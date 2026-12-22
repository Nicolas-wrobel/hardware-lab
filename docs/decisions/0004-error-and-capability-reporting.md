# ADR-0004 — Error and capability reporting

| | |
|---|---|
| Status | Accepted |
| Date | 2026-12-22 |
| Decided by | Owner (accepted on 2026-12-22) |

## Context

HardwareLab must distinguish unavailable, permission-denied, unsupported and failed reads
and never substitute a guessed value (FR-110). Benchmark runs have several legitimate
outcomes: verified, verification failed, cancelled (FR-203, NFR-013). Invalid input and
corrupted files must produce explicit errors without crashing (NFR-015), and errors must
never be swallowed (NFR-016). The repository instructions require a documented error
policy. `std::expected` is a C++23 feature and is outside the C++20 baseline (ADR-0001).

## Alternatives considered

1. **Exceptions for everything:** familiar, but treats expected situations (a missing sensor,
   a cancelled run) as exceptional, and makes partial results awkward to represent.
2. **Error codes everywhere** (return codes or `std::error_code` output parameters): explicit,
   but verbose, easy to ignore, and poor at carrying values together with a status.
3. **A general result type** (a custom `Result<T, E>` or the third-party `tl::expected`):
   explicit and composable, but either custom infrastructure to maintain or a new dependency,
   and still needs a separate concept for per-field capability status.
4. **Hybrid policy:** expected outcomes are values with dedicated types; truly exceptional
   failures are standard exceptions caught at a single boundary in each application.

## Decision

Hybrid policy:

| Situation | Representation |
|---|---|
| Inspected item missing, forbidden, unsupported or failed | `Capability<T>`: a value, or a status (`available`, `unavailable`, `permission_denied`, `unsupported`, `failed`) with a human-readable reason |
| Invalid user input | Validation returns a list of configuration errors as values |
| Run outcome | An outcome enumeration (`verified`, `verification_failed`, `cancelled`, `resource_error`); summary statistics present only when verified |
| Unreadable or unrecognised result file | Format error returned as a value, with line and reason |
| Unexpected I/O failure, violated invariant, unforeseen allocation failure | Standard exception, caught once at the top of each application, reported with a message and mapped to the internal-error exit status |
| Process exit status | Enumeration owned by the CLI |

Additional rules:

- OS error codes are translated into capability statuses by documented mapping functions in
  `hwlab_platform`.
- No catch-all handler other than the single application-level boundary.
- Programming errors (violated preconditions) are not silently tolerated; how they are
  detected (assertions, contracts in debug builds) is defined with the build configuration.
- No exception crosses a foreign ABI boundary, if one is ever introduced.

## Consequences

- Missing hardware information and run outcomes are ordinary data that clients display
  explicitly.
- Tests can exercise every status and outcome without triggering exceptions.
- Two mechanisms coexist; the boundary between "expected" and "exceptional" must be applied
  consistently in reviews.
- If the project moves to C++23 later, the dedicated result types may be revisited in favour
  of `std::expected` through a new ADR.

## Open details

- Exact list of configuration error kinds and their messages.
- Exact numeric values of exit statuses (documented with the CLI).
- Precondition-checking mechanism in debug builds.
