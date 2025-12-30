# Crucible

**Deterministic local build orchestration for polyglot projects, without replacing the toolchains.**

[![Java](https://img.shields.io/badge/JAVA-25-ffb86b?style=for-the-badge&logo=openjdk&logoColor=0b0d10&labelColor=1b1f27)](https://openjdk.org/)
[![Maven](https://img.shields.io/badge/BUILD-MAVEN-c71a36?style=for-the-badge&logo=apachemaven&logoColor=0b0d10&labelColor=1b1f27)](https://maven.apache.org/)
[![CI](https://github.com/Sifr-Dev/Crucible/actions/workflows/ci.yml/badge.svg)](https://github.com/Sifr-Dev/Crucible/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/LICENSE-MIT-2ea043?style=for-the-badge&labelColor=1b1f27)](LICENSE)

**English** · [العربية](README.ar.md)

## What it is

Crucible is a Java 25 CLI that executes a declared target graph and invokes the
real installed compilers and build tools. A target declares its recipe, working
directory, inputs, outputs, environment allowlist, timeout and dependencies.
Crucible fingerprints that declaration, schedules independent targets in
parallel, and restores only successful outputs whose fingerprint still matches.

Adapters exist for cmake, ninja, cargo, zig, go, gradle, maven, dotnet, uv, node,
dart and arbitrary argv. Ten of the eleven tool adapters have been verified end
to end against the real toolchain, cold build plus warm cache hit. The Gradle
adapter is unverified because a distribution Gradle differs from a project
wrapper.

Requirements: JDK 25+ and Maven 3.10+.

## Install

```sh
git clone https://github.com/Sifr-Dev/Crucible.git
cd Crucible
mvn clean verify
```

The build produces `target/sifr-crucible.jar`; `bin/sifr-crucible` runs it.

| Variable | Default | Meaning |
|---|---|---|
| `CRUCIBLE_HOME` | repository containing `bin/` | installation root |
| `CRUCIBLE_JAR` | `$CRUCIBLE_HOME/target/sifr-crucible.jar` | explicit jar path |
| `JAVA_HOME` | `java` from `PATH` | when set, uses `$JAVA_HOME/bin/java` |

There is no system installer. To use it on another host, copy the jar and the
launcher or point `CRUCIBLE_JAR` at the jar. A missing jar prints
`Crucible jar not found` and exits 2.

## Quick start

A manifest is a JSON file with a version and a list of targets:

```json
{
  "version": 1,
  "targets": [
    {
      "id": "generate",
      "adapter": "exec",
      "argv": ["/bin/sh", "-c", "printf 'generated from declared input\\n' > generated.txt"],
      "inputs": ["input.txt"],
      "outputs": ["generated.txt"]
    }
  ]
}
```

The example in `examples/exec/crucible.json` adds a `verify` target that depends
on `generate` and compares the output:

```sh
bin/sifr-crucible plan examples/exec/crucible.json
bin/sifr-crucible run  examples/exec/crucible.json
bin/sifr-crucible run  examples/exec/crucible.json   # CACHE_HIT
bin/sifr-crucible why  examples/exec/crucible.json
```

The second run prints `CACHE_HIT restored verified outputs` for both targets.
Cache entries live under `.crucible/cache` inside the project that owns the
manifest. The commands are `plan`, `run`, `graph` and `why`; `--jobs N` bounds
parallelism, defaulting to `min(cores, 8)`.

Contributor rules, including the adapter contract and the test requirements, are
in [CONTRIBUTING.md](CONTRIBUTING.md).

## Current capabilities

- **Strict version-1 JSON manifests** with typed targets, relative working
  directories, declared inputs and outputs, dependencies, environment
  allowlists, explicit argv and timeouts.
- **Lexicographic DAG planning and explicit cycle detection.**
- **Content-addressed, domain-separated target fingerprints** covering the
  recipe, file contents, environment and transitive dependencies. File mtimes do
  not affect the fingerprint.
- **Real process execution** with bounded output capture and timeout
  termination; children are killed on interruption.
- **Bounded parallel scheduling** with deterministic plan-order reporting. A
  failure skips only transitive dependents.
- **Success-only local output caching with verified restore.** Failed and
  timed-out targets are never cached; corrupt cache entries are rejected;
  executable permission bits survive restore.
- **`plan`, `run`, `graph` and `why` commands** for inspection.
- **Eleven tool adapters plus arbitrary argv**, ten verified end to end.

The code path and test behind each item are listed in
[docs/VERIFICATION.md](docs/VERIFICATION.md).

## Verification

On my machine (Temurin JDK 25 and JDK 27, Maven 3.10.0, Linux x86-64):

```sh
mvn --batch-mode clean verify
```

Both JDKs report `BUILD SUCCESS`, 12 tests, 0 failures, 0 errors, 0 skipped.
The suite covers DAG order and cycles, fingerprint stability, interruption,
timeout, parallelism, failure containment, cache verification and permission
restore. The CLI path was run through `bin/sifr-crucible` against
`examples/exec/crucible.json`: the first `run` reported `SUCCEEDED` for both
targets, and the second reported `CACHE_HIT restored verified outputs` for both.
The per-test detail is in [docs/VERIFICATION.md](docs/VERIFICATION.md).

## Benchmarks

No performance benchmark is published. Cache-hit and scheduling claims are
correctness claims proven by the tests, not throughput measurements.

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

## What it does not do

Crucible does not run a remote or shared cache, does not distribute execution,
does not isolate process groups or cgroups, does not infer a closed-world
toolchain dependency graph, and does not describe a reproducible environment
across machines.

## Documentation languages

- English: this file
- Arabic: [README.ar.md](README.ar.md), [docs/ar/ENGINEERING.md](docs/ar/ENGINEERING.md)

## License

MIT; see [LICENSE](LICENSE).
