# Crucible

**Deterministic local build orchestration for polyglot projects, without replacing the toolchains.**

[![Java](https://img.shields.io/badge/JAVA-25-ffb86b?style=for-the-badge&logo=openjdk&logoColor=0b0d10&labelColor=1b1f27)](https://openjdk.org/)
[![Maven](https://img.shields.io/badge/BUILD-MAVEN-c71a36?style=for-the-badge&logo=apachemaven&logoColor=0b0d10&labelColor=1b1f27)](https://maven.apache.org/)
[![CI](https://github.com/Sifr-Dev/Crucible/actions/workflows/ci.yml/badge.svg)](https://github.com/Sifr-Dev/Crucible/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/LICENSE-MIT-2ea043?style=for-the-badge&labelColor=1b1f27)](LICENSE)

<img src="assets/negative-mark.svg" alt="Negative" width="56" height="56">

**English** · [العربية](README.ar.md)

## What it is

Crucible is a Java 25 CLI that executes a declared target graph and invokes the
real installed compilers and build tools. A target declares its recipe, working
directory, inputs, outputs, environment allowlist, timeout and dependencies.
Crucible fingerprints that declaration, schedules independent targets in
parallel, and restores only successful outputs whose fingerprint still matches.

## Current capabilities

- **Strict version-1 JSON manifests** with typed targets, relative working
  directories, declared inputs/outputs, dependencies, environment allowlists,
  explicit argv and timeouts.
  Proof: `src/main/java/dev/sifr/crucible/ManifestParser.java`,
  `src/main/java/dev/sifr/crucible/Manifest.java`.
- **Lexicographic DAG planning and explicit cycle detection.**
  Proof: `src/main/java/dev/sifr/crucible/Dag.java`,
  `CrucibleTest.deterministicDagAndCycleDetection`.
- **Content-addressed, domain-separated target fingerprints** covering the
  recipe, file contents, environment and transitive dependencies. File mtimes
  do not affect the fingerprint.
  Proof: `src/main/java/dev/sifr/crucible/FingerprintCalculator.java`,
  `CrucibleTest.inputContentChangesTransitiveFingerprintButMtimeDoesNot`.
- **Real process execution with bounded output capture and timeout
  termination.** Children are killed on interruption.
  Proof: `src/main/java/dev/sifr/crucible/ProcessExecutor.java`,
  `CrucibleTest.interruptedExecutionTerminatesChildProcess`.
- **Bounded parallel scheduling** (`--jobs N`, default `min(cores, 8)`) with
  deterministic plan-order reporting. A failure skips only transitive
  dependents.
  Proof: `src/main/java/dev/sifr/crucible/CrucibleRunner.java`,
  `CrucibleTest.parallelExecutionPreservesDependenciesAndOrder`,
  `CrucibleTest.parallelFailureSkipsTransitiveDependentsAndNeverCaches`.
- **Success-only local output caching with verified restore.** Failed and
  timed-out targets are never cached; corrupt cache entries are rejected rather
  than trusted; executable permission bits survive restore.
  Proof: `src/main/java/dev/sifr/crucible/LocalCache.java`,
  `CrucibleTest.realExecutionPublishesAndRestoresOnlySuccessfulOutputs`,
  `CrucibleTest.corruptCacheIsReportedRatherThanTrusted`,
  `CrucibleTest.cacheRestorePreservesExecutablePermission`.
- **`plan`, `run`, `graph` and `why` commands** for inspection.
  Proof: `src/main/java/dev/sifr/crucible/Main.java`.
- **Adapters for cmake, ninja, cargo, zig, go, gradle, maven, dotnet, uv, node,
  dart and arbitrary argv.** Ten of the eleven tool adapters have been verified
  end to end against the real toolchain (cold build plus warm cache hit); the
  Gradle adapter remains unverified because a distribution Gradle differs from
  a project wrapper. Proof: `src/main/java/dev/sifr/crucible/Adapters.java`,
  `docs/ENGINEERING.md`, `examples/`.

## Quick start

Requirements: JDK 25+ and Maven 3.10+.

```sh
git clone https://github.com/Sifr-Dev/Crucible.git
cd Crucible
JAVA_HOME=/usr/lib/jvm/java-25-openjdk mvn clean verify

bin/sifr-crucible plan examples/exec/crucible.json
bin/sifr-crucible run  examples/exec/crucible.json
bin/sifr-crucible run  examples/exec/crucible.json   # CACHE_HIT
bin/sifr-crucible why  examples/exec/crucible.json
```

The `bin/sifr-crucible` launcher runs `target/sifr-crucible.jar`. It honours
`CRUCIBLE_HOME` (installation root, default: the repository containing the
launcher) and `CRUCIBLE_JAR` (explicit jar path). Cache entries live under
`.crucible/cache` inside the project that owns the manifest.

Use feature branches and Conventional Commits. Every semantic change requires
executable tests. Do not describe a child process as a security sandbox, or
sequential scheduling as parallel.

## Verification

Executed on 2026-11-29 with Temurin JDK 25 and JDK 27, Maven 3.10.0, Linux
x86-64:

```sh
JAVA_HOME=/usr/lib/jvm/java-25-openjdk mvn --batch-mode clean verify
JAVA_HOME=/usr/lib/jvm/java-27-openjdk mvn --batch-mode clean verify
```

Observed on both JDKs: `BUILD SUCCESS`, 12 tests, 0 failures, 0 errors, 0
skipped. The suite covers DAG order and cycles, fingerprint stability,
interruption, timeout, parallelism, failure containment, cache verification and
permission restore.

The CLI path above was executed through `bin/sifr-crucible` against
`examples/exec/crucible.json`: the first `run` reported `SUCCEEDED` for both
targets, and the second reported `CACHE_HIT restored verified outputs` for
both.

## Architecture

```text
src/main/java/dev/sifr/crucible
  Main.java                 CLI: plan, run, graph, why
  ManifestParser.java       strict version-1 JSON validation
  Manifest.java / Target.java  declared build model
  Dag.java                   topological planning and cycle detection
  FingerprintCalculator.java content/environment/recipe hashing
  CrucibleRunner.java        ready-set scheduling and failure propagation
  ProcessExecutor.java       ProcessBuilder, output drains, timeouts
  LocalCache.java            verified success-only output cache
  Adapters.java              toolchain-specific argv construction
  Command.java / Json.java / Hashing.java / ShellDisplay.java
bin/sifr-crucible            launcher around the packaged jar
bench/                       adapter matrix and scheduling benchmark scripts
docs/decisions               recorded design decisions
examples/                    executable manifests
```

## Benchmarks

No performance benchmark is published. Cache-hit and scheduling claims are
correctness claims proven by the tests above, not throughput measurements.

## Limitations

- No remote cache, distributed worker, process-group guarantee or security
  sandbox.
- Toolchain contents not declared by a target are not reproducible.
- Symlink inputs are rejected.
- A failed or timed-out action is never cached.
- Adapters do not emulate the underlying build engine's complete dependency
  graph; CMake configuration, lockfiles and native inputs must be declared.
- The Gradle adapter is unverified end to end.
- Cache entries are machine-local because environment paths participate in the
  fingerprint.
- A target that cannot start fails alone; this is containment, not retry.

## Roadmap (NOT IMPLEMENTED)

- Remote and shared cache.
- Distributed execution.
- Process-group and cgroup isolation.
- Verified Gradle adapter and additional toolchain coverage.
- Closed-world toolchain dependency inference.
- Cross-machine reproducible environment descriptions.

## Documentation languages

- English: this file
- Arabic: [README.ar.md](README.ar.md), [docs/ar/ENGINEERING.md](docs/ar/ENGINEERING.md)

## License

MIT; see [LICENSE](LICENSE).
