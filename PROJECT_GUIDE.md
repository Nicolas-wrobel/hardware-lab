# HardwareLab — Project guide

The entry point to the project's documentation and way of working. This guide links to the
specialised documents; it does not repeat them.

## 1. Current state

Snapshot on 2026-12-23. This section is updated in the change that alters the state.

- **Milestone:** M0 Foundation — in progress ([roadmap](docs/roadmap.md)).
- **Done:** design documents and ADR-0001 to ADR-0007 accepted; MIT license; Git line-ending
  rules; CMake skeleton with presets, x86-64 guard and generated build information
  (verified on Linux only).
- **Next:** GoogleTest and first unit tests, then formatting and static analysis
  configuration, units, statistics and the command-line skeleton.
- **Not yet available:** tests, the `hardwarelab` executable, Windows validation, continuous
  integration.
- **Backlog:** GitHub milestones and issues are not created yet.

## 2. Reading order

1. [README.md](README.md) — what HardwareLab is and its public status.
2. [docs/vision.md](docs/vision.md) — purpose, users, scope, non-goals.
3. [docs/requirements.md](docs/requirements.md) — FR/NFR requirements and open quantitative
   objectives.
4. [docs/architecture.md](docs/architecture.md) and [docs/decisions/](docs/decisions/README.md) —
   components, data flows and accepted decisions.
5. [docs/coding-standards.md](docs/coding-standards.md) — how code is written and reviewed.
6. [docs/testing-strategy.md](docs/testing-strategy.md) — how behaviour is verified.
7. [docs/development.md](docs/development.md) — machine setup, presets and commands.
8. [docs/roadmap.md](docs/roadmap.md) — milestones and their exit criteria.

## 3. Document index

| Document | Role | Status |
|---|---|---|
| [CLAUDE.md](CLAUDE.md) | Instructions for the AI assistant working in this repository | Maintained by the owner |
| [docs/vision.md](docs/vision.md) | Purpose and scope | Accepted |
| [docs/requirements.md](docs/requirements.md) | Requirements with stable identifiers | Accepted |
| [docs/architecture.md](docs/architecture.md) | Architecture and evolution path | Current |
| [docs/decisions/](docs/decisions/README.md) | Architecture decision records | ADR-0001 to ADR-0007 accepted |
| [docs/coding-standards.md](docs/coding-standards.md) | Coding, warning, CMake and review rules | Accepted |
| [docs/testing-strategy.md](docs/testing-strategy.md) | Test categories, evidence levels, fixtures | Accepted |
| [docs/development.md](docs/development.md) | Toolchains, setup, presets, Git workflow | Draft (M0) |
| [docs/roadmap.md](docs/roadmap.md) | Milestones | Accepted |
| GitHub Issues | Operational backlog | Not created yet |

## 4. Issue workflow

1. **Issue** — each piece of work starts from a GitHub issue with acceptance criteria and
   requirement identifiers.
2. **Understand and plan** — read the issue and the relevant documents. Architecture,
   dependency, public-contract and learning-critical work is explained and approved before
   editing.
3. **Branch** — one branch per issue ([development.md](docs/development.md), section 11).
4. **Implement and test** — follow [coding-standards.md](docs/coding-standards.md) and
   [testing-strategy.md](docs/testing-strategy.md).
5. **Verify** — run the relevant presets; report what was run, at which evidence level, and
   what was not run.
6. **Review** — the owner reviews the change with the checklist in
   [coding-standards.md](docs/coding-standards.md), section 21.
7. **Pull request and merge** — `Closes #<number>`; squash merge.
8. **Close** — affected documentation is updated in the same change; this guide's current
   state is updated if it changed.

## 5. Definition of done

A change is done when:

- its acceptance criteria are met;
- code and tests are reviewed, including edge cases and failure paths;
- builds have zero warnings, formatting and static analysis are clean (once configured);
- verification results are reported accurately — passed, failed or not run, per evidence
  level;
- affected documentation is updated, or explicitly listed as pending.

The full rule is in [CLAUDE.md](CLAUDE.md) ("Completion and documentation").

## 6. Continuity rules

- Start every working session with this guide, the documents and ADRs relevant to the task,
  and `git status`.
- Code and build output are evidence of current behaviour, not proof of correct design.
  Report any disagreement between documents, code and decisions, and propose a resolution.
- Significant decisions are recorded as ADRs; a proposal is not accepted until the owner
  approves it.
- The backlog lives in GitHub Issues; the roadmap tracks milestones only.
- Never present planned features, unexecuted tests or unverified hardware support as done.
- End each working session with a short summary: what changed, why, verification,
  limitations, next action.
