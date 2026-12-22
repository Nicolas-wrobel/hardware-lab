# ADR-0002 — UI-independent core; CLI and GUI as independent clients

| | |
|---|---|
| Status | Accepted |
| Date | 2026-12-22 |
| Decided by | Owner (confirmed in repository instructions and during planning) |

## Context

HardwareLab starts with a command-line interface. A Qt 6 Widgets desktop interface is
planned after the first validated benchmark. Measurement logic must be identical regardless
of the interface, testable without a GUI, and free from UI framework constraints.

## Alternatives considered

- **Qt-based core:** convenient Qt types and threading, but ties every component to Qt,
  makes the CLI depend on a GUI framework and makes core tests heavier.
- **GUI as the primary client, CLI as a thin wrapper around it:** couples the CLI to the GUI
  and delays a usable MVP.
- **UI-independent core with independent clients:** the core uses only the C++ standard
  library; each client performs orchestration and presentation only.

## Decision

- The portable core depends only on the C++ standard library and never on Qt or on a user
  interface.
- The CLI and the future desktop application are independent clients of the same core.
  Neither depends on the other.
- Clients perform orchestration and presentation; they contain no benchmark algorithms.

## Consequences

- Qt types and signals do not appear in core interfaces; the desktop client converts
  between core types and Qt types.
- Long-running core operations must be callable from a worker thread and support
  cancellation, so that the GUI thread is never blocked (detailed in ADR-0005).
- Core behaviour is fully testable without a GUI.
