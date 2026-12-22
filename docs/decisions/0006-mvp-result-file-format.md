# ADR-0006 — MVP result file format

| | |
|---|---|
| Status | Accepted |
| Date | 2026-12-22 |
| Decided by | Owner (accepted on 2026-12-22) |

## Context

The MVP must save benchmark results to a local file containing reproducibility metadata,
all raw samples, summary statistics and verification status, in a plain-text, documented,
versioned format readable without HardwareLab (FR-302, NFR-002). It must also read such files
back and reject unknown versions or corrupted content explicitly (FR-303). The owner chose a
simple format for the MVP and wants to revisit it later (deferred decision D-01). No runtime
dependency is approved.

## Alternatives considered

1. **Line-oriented `key = value` text with sections** (for example a metadata section and a
   samples section), with a format version on the first line: human-readable, trivial to
   parse without a library, easy to inspect in a text editor.
2. **CSV:** natural for samples, awkward for nested or heterogeneous metadata; usually needs
   two files or ad hoc conventions.
3. **JSON written by hand:** widely understood, but reading it back requires a JSON parser;
   a hand-written parser is error-prone.
4. **JSON with a third-party library:** robust and structured, but adds a runtime dependency
   that requires its own decision.

## Decision

- MVP format: UTF-8 plain text, line-oriented `key = value` entries grouped in named sections,
  with a mandatory format identifier and version on the first line, and one sample per line in
  the samples section.
- Every quantity states its unit explicitly in the key name or value (NFR-001).
- Unknown metadata is written as `unknown` (NFR-002).
- The reader rejects an unknown format version and any malformed line with an explicit error
  that names the line.
- The exact grammar is specified in the documentation together with the first implementation.

## Consequences

- No runtime dependency; reading and writing are fully testable with fixtures.
- Files are easy to inspect, compare with text tools and keep outside version control.
- The format is specific to HardwareLab; other tools need a small conversion step.
- A structured format (for example JSON) or local storage remains possible later through a new
  ADR (D-01). The version line allows old files to be recognised.
