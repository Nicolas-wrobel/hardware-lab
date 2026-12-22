# Architecture decision records

This folder records significant decisions about HardwareLab.

## Rules

- One decision per file, named `NNNN-short-title.md`, numbered sequentially.
- Each record contains: status, date, context, alternatives considered, decision and
  consequences.
- A record is **Proposed** until the owner explicitly accepts it. Only the owner moves a
  record to **Accepted**.
- An accepted record is not rewritten. To change a decision, write a new record and mark the
  old one **Superseded by ADR-NNNN**.
- Possible statuses: Proposed, Accepted, Rejected, Superseded.

## Index

| ADR | Title | Status |
|---|---|---|
| [0001](0001-cpp20-cmake-linux-windows.md) | C++20, CMake, Linux and Windows x86-64 | Accepted |
| [0002](0002-ui-independent-core-and-clients.md) | UI-independent core; CLI and GUI as independent clients | Accepted |
| [0003](0003-module-structure-and-os-isolation.md) | Module structure and OS isolation | Accepted |
| [0004](0004-error-and-capability-reporting.md) | Error and capability reporting | Accepted |
| [0005](0005-mvp-threading-and-cancellation.md) | MVP threading and cancellation | Accepted |
| [0006](0006-mvp-result-file-format.md) | MVP result file format | Accepted |
| [0007](0007-mvp-third-party-dependencies.md) | MVP third-party dependencies | Accepted |
