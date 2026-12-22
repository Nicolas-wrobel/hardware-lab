# HardwareLab — Repository instructions

## Mission and priorities
HardwareLab is a local, cross-platform hardware diagnostics, benchmarking and performance analysis laboratory. It is both a usable product and a learning project for systems and scientific software engineering.
- Prioritize correctness, safety, maintainability, reproducible measurements and learning over feature count or premature optimization.
- The owner is an experienced C# application developer rebuilding practical expertise in modern C++, native APIs, memory, CPU architecture, concurrency and numerical computing.
- Explain technical decisions in French. Write source code, identifiers, comments, commit suggestions and repository documentation in English unless requested otherwise.
- Never present planned features, unexecuted tests, hypothetical measurements or unsupported hardware capabilities as implemented or verified.

## Project baseline
- Primary language: C++20 and the standard library. No Rust, C#, Java, cloud services or container infrastructure in the initial scope.
- Target initially: Linux (Ubuntu 24.04 development host) and Windows 11, x86-64. Other architectures and operating systems are future possibilities, not supported targets.
- Build: CMake, Ninja, GCC/Clang on Linux and MSVC on Windows. Verify installed versions before setting minimum requirements.
- Tests: GoogleTest and CTest; formatting and static analysis: clang-format and clang-tidy.
- Start with a reusable native library and a CLI; introduce Qt 6 Widgets after the first validated benchmark. The core must not depend on Qt.
- SQLite, JSON libraries, SIMD, assembly and GPU computing are incremental choices, not mandatory foundation dependencies.
- Local, read-only hardware inspection by default; no mandatory network access, account or telemetry service.

## Sources of truth and continuity
- Start each task by reading PROJECT_GUIDE.md if present, relevant docs and accepted ADRs, then inspect the actual repository and git status.
- README.md describes public, verified capabilities; PROJECT_GUIDE.md indexes project documentation and workflow; docs/ contains requirements, architecture and technical policies.
- Accepted ADRs record significant decisions. GitHub Issues track work; roadmap tracks milestones, not duplicate daily tasks. Never assume remote issues are accessible.
- Treat code and actual build/test output as evidence of current behavior, not proof that the design is correct. If documentation, code or accepted decisions disagree, report the discrepancy and propose a resolution.
- During bootstrap, missing documents are expected. Do not invent their contents, commands, versions or completed milestones.
- Do not silently change project direction, accepted ADRs, these instructions or the definition of done.

## Working agreement
- Default to collaborative engineering: understand the request, inspect relevant files, identify constraints, propose a bounded change and its verification.
- For architecture changes, new dependencies, public contracts, privileges, major refactors or ambiguous scope, present alternatives, trade-offs and a plan; wait for explicit approval before editing.
- For routine, explicitly requested changes within an approved task, proceed without unnecessary confirmation. Keep changes small and reviewable.
- Stay within the current task. Do not scaffold future modules, introduce abstraction layers, rewrite unrelated code or add speculative features.
- Before implementation of a learning-critical feature, explain the underlying concept, invariants, edge cases and implementation choices. Offer a small hands-on exercise or let the owner implement the key part when appropriate.
- If asked for explanation or review only, do not edit files. If asked to write code, provide a complete bounded implementation rather than unexplained fragments.
- Prefer official standards, compiler/OS/vendor documentation and primary technical references. Distinguish documented facts, assumptions and hypotheses. Never fabricate citations.

## Architecture boundaries
- Keep portable algorithms and domain data independent of UI and OS-specific headers.
- Isolate Linux and Windows APIs behind narrow platform interfaces when an actual variation requires one; use CMake target selection for platform-specific sources.
- CLI and desktop are independent clients of the same core; UI performs orchestration/presentation, not benchmark algorithms.
- Prefer clear concrete types and composition. Introduce interfaces only for real variation, testability or boundaries; avoid speculative plugin frameworks, DDD and microservices.
- Report unsupported capabilities explicitly. Distinguish unavailable, permission denied, unsupported and failed reads; never substitute zero or a guessed measurement.
- Design long-running work with explicit ownership, cancellation and clean shutdown. Do not block the GUI thread or update widgets from worker threads.

## C++ engineering rules
- Use RAII and value semantics by default; prefer standard containers, algorithms and scoped resource wrappers.
- Use unique_ptr for exclusive dynamic ownership, shared_ptr only for justified shared lifetime, and raw pointers/references as non-owning views with documented lifetime constraints.
- Avoid naked owning new/delete, unchecked buffer access, dangling views, data races, undefined behavior and implicit narrowing. Validate sizes, units, ranges and conversions at boundaries.
- Use const-correctness, explicit initialization, meaningful names and small cohesive functions. Use fixed-width integer types where binary formats or hardware registers require them.
- Do not add blanket noexcept, catch-all handlers, global mutable state, using namespace std in headers or unnecessary macros. Do not silently suppress warnings or analyzer findings.
- Use a documented error policy. Never swallow errors; do not throw across foreign ABI boundaries if such a boundary is later introduced.
- Keep public headers self-contained. Prefer target-based CMake, explicit source lists and scoped dependencies; no absolute machine paths in committed configuration.
- Introduce concurrency only with a reason; document shared state, synchronization and cancellation. Prefer standard RAII concurrency primitives where appropriate.
- Use scalar reference implementations before SIMD/GPU variants. Detect required CPU and OS capabilities at runtime before executing optional instructions; retain a supported fallback.

## Measurement and scientific integrity
- Separate correctness tests from performance measurements; use optimized builds for reported performance and record build flags.
- Define the measured quantity, units, workload, input, timing boundary and expected correctness before benchmarking.
- Use an appropriate monotonic clock for elapsed time; ensure observable results so the compiler cannot remove the workload. Inspect generated assembly when necessary.
- Validate results with known cases or a reference implementation; use justified tolerances for floating-point work. Avoid fast-math or changing numerical precision without documenting consequences.
- Record hardware/OS, compiler and flags, benchmark version, workload parameters, repetitions and relevant environmental conditions. Mark unknown metadata as unknown.
- Use warm-up and repetitions where justified; retain raw samples and report dispersion as well as central tendency. Do not silently discard outliers or claim statistical significance without a suitable method.
- Separate benchmark timing from setup, logging, UI, serialization and verification unless explicitly measuring end-to-end behavior. Document monitoring overhead and thermal/power confounders.
- Never claim an optimization is faster, safer or more accurate without evidence and a fair comparison. Never imply that a passed stress test proves complete system stability.

## Hardware safety and permissions
- Default to ordinary user permissions and read-only APIs. Never change clocks, voltage, fan settings, firmware, BIOS, MSRs or device registers as part of this project baseline.
- No custom kernel drivers, bypassing OS protections, disabling security features, sudo/admin escalation, or system configuration changes without explicit approval and a documented need.
- Before running real benchmarks or stress loads, explain expected duration, resource usage and thermal implications; obtain approval for sustained or heavy loads. Prefer short bounded tests, cancellation and conservative defaults.
- For hardware collection, use documented APIs and check capabilities, permissions and error returns. Do not promise universal sensor access.
- Do not expose secrets, machine identifiers or private hardware logs in public files without review. Keep raw local measurements out of Git by default.

## Build and verification
- Discover real build commands from CMakePresets.json and docs/development.md. Until they exist, describe commands as proposals, not established workflows.
- Configure, build and test using the appropriate native toolchain. Never claim Windows or hardware validation from a Linux-only run or hosted CI.
- Test deterministic algorithms, boundary conditions, invalid inputs, unavailable capabilities and failure paths. Prefer fixtures/fakes for hardware-dependent logic.
- Keep tests independent of privileged access, specific hardware and timing thresholds unless explicitly designated manual/benchmark tests.
- Use compiler warnings, clang-format, clang-tidy and supported sanitizers. Debug/sanitizer runs are not performance evidence.
- Do not disable tests or weaken assertions to make CI pass. If a command cannot run, report the exact limitation and what remains to verify.
- Before concluding, inspect the diff; report commands actually run and outcomes, tests not run, and remaining platform or hardware validation.

## Git, dependencies and security
- Inspect git status and preserve existing user changes. No destructive cleanup, history rewriting, force pushes, resets, commits, pushes or releases without explicit authorization.
- Do not install system packages, fetch executable scripts, change global configuration, add secrets or introduce dependencies without approval. Ordinary approved build/test commands may use already approved dependencies.
- For new dependencies, justify necessity, alternatives, version pinning, license, platform support and maintenance cost. Avoid floating dependency versions in reproducible builds.
- Keep build outputs, local presets, IDE-local settings, credentials and machine-specific measurement files out of version control.
- Prefer small, meaningful commit suggestions; do not claim a commit or remote action occurred unless verified.

## Completion and documentation
A task is done only when its agreed acceptance criteria are met, relevant code and tests are reviewed, verification outcomes are accurately reported, and affected documentation is updated or explicitly identified as pending.
- Update only documentation affected by the change; keep roadmap status and README claims truthful.
- Significant decisions require an ADR with context, alternatives, decision, consequences and status; proposals are not accepted until the owner approves them.
- Record experimental methods and results in docs/experiments/ when useful, without turning every session into a mandatory report.
- End implementation sessions with a concise French summary: what changed, why, verification (pass/fail/not run), limitations, and the next concrete action. For learning-critical work, add one key concept worth retaining.
