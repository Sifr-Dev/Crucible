<p align="center"><img src="assets/brand/product.svg" alt="Crucible" width="64" height="64"></p>

# Crucible

**Deterministic local build orchestration for polyglot projects, without replacing the toolchains.**

[![Java](https://img.shields.io/badge/JAVA-25-ffb86b?style=for-the-badge&logo=openjdk&logoColor=0b0d10&labelColor=1b1f27)](https://openjdk.org/)
[![Maven](https://img.shields.io/badge/BUILD-MAVEN-c71a36?style=for-the-badge&logo=apachemaven&logoColor=0b0d10&labelColor=1b1f27)](https://maven.apache.org/)
[![CI](https://github.com/Sifr-Dev/Crucible/actions/workflows/ci.yml/badge.svg)](https://github.com/Sifr-Dev/Crucible/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/LICENSE-MIT-2ea043?style=for-the-badge&labelColor=1b1f27)](LICENSE)

**English** · [العربية](README.ar.md)

## What it is

Crucible is a Java 25 command line tool for repositories that already build
with real toolchains and want the ordering, parallelism and cache decisions in
one declared place. A target names its recipe, working directory, inputs,
outputs, environment allowlist, timeout and dependencies. Crucible fingerprints
that declaration, schedules independent targets in parallel, invokes the
installed compilers and build tools, and restores only successful outputs whose
fingerprint still matches.

It is for polyglot projects where a Makefile or a pile of shell scripts has
become the only description of the build. The graph stays explicit, the tools
stay the ones the project already uses, and a second run is a cache decision
rather than a guess.

There are adapters for cmake, ninja, cargo, zig, go, gradle, maven, dotnet, uv,
node, dart and arbitrary argv. Ten of the eleven tool adapters are verified end
to end against the real toolchain, cold build plus warm cache hit. Gradle is the
exception: the adapter invokes `gradle` from `PATH`, and a project that pins a
wrapper version is better expressed as an `exec` target that runs `./gradlew`.

Requirements: JDK 25 or newer. Maven 3.10 or newer is needed to build from
source.

## Quick start

The example in `examples/exec` has two targets. `generate` writes
`generated.txt` from `input.txt`. `verify` depends on `generate` and compares
the output with `expected.txt`.

```sh
git clone https://github.com/Sifr-Dev/Crucible.git
cd Crucible
mvn -q verify

bin/sifr-crucible plan examples/exec/crucible.json
bin/sifr-crucible run  examples/exec/crucible.json
bin/sifr-crucible run  examples/exec/crucible.json
```

`plan` prints the resolved command for each target:

```text
generate [exec] /bin/sh -c printf 'generated from declared input\n' > generated.txt -> [generated.txt]
verify [exec] /bin/sh -c cmp generated.txt expected.txt -> []
```

The first `run` executes both targets:

```text
generate SUCCEEDED
verify SUCCEEDED
```

The second `run` restores both from the local cache:

```text
generate CACHE_HIT restored verified outputs
verify CACHE_HIT restored verified outputs
```

The cache is written to `examples/exec/.crucible/cache`. Use `why` to inspect a
target fingerprint:

```sh
bin/sifr-crucible why examples/exec/crucible.json
```

The commands are `plan`, `run`, `graph` and `why`. `--jobs N` bounds
parallelism and defaults to `min(cores, 8)`. With no target names, every target
is selected. With names, each named target and all of its transitive
dependencies are selected in global plan order.

## How it decides

- **Plan.** Targets are ordered topologically with a lexicographic ready queue.
  A cycle fails before anything runs.
- **Fingerprint.** A target hash covers the resolved recipe, the content of
  every declared input, the values of the allowlisted and adapter-required
  environment variables, and the transitive fingerprints of its dependencies.
  File mtimes do not participate.
- **Cache.** An entry is a hit only when the fingerprint matches and every
  stored blob still matches its SHA-256. Restore reproduces the bytes and the
  POSIX permission bits. Failed and timed-out targets are never cached.
- **Containment.** A target that cannot start fails alone. Its dependents are
  skipped. Independent targets continue.

The full contract, including what is deliberately outside it, is in
[docs/DETERMINISM.md](docs/DETERMINISM.md).

## What it does not do

Crucible does not replace a compiler, package manager or build system. It does
not run a remote or shared cache, distribute execution across machines, sandbox
a process, isolate a process group, infer a closed-world toolchain dependency
graph, or make a toolchain reproducible across machines. It does not pin
toolchain versions and does not verify that a compiler produces the same output
twice.

## Documentation

| Document | Contents |
|---|---|
| [Architecture](docs/ARCHITECTURE.md) | Pipeline, components, scheduling, process model, cache layout |
| [Determinism contract](docs/DETERMINISM.md) | What a fingerprint covers, what it excludes, what is guaranteed |
| [Verification](docs/VERIFICATION.md) | Test suite, CLI evidence, adapter matrix on this machine |
| [Benchmarks](docs/BENCHMARKS.md) | Measured scheduling and cache numbers on this machine |
| [Limits](docs/LIMITS.md) | Execution, cache, determinism, platform and security boundaries |

Arabic editions: [README.ar.md](README.ar.md) and [docs/ar](docs/ar).

## Releases

The current release is 0.2.0. GitHub Releases carry the packaged jar, a
launcher tarball and `SHA256SUMS`; the 0.2.0 assets are
`sifr-crucible-0.2.0.jar` and `sifr-crucible-0.2.0.tar.gz`, both built from the
tag with `dev.sifr.crucible.Main`. The v0.1.0 assets predate the rename and keep
their `sifr-forge-0.1.0` file names and `dev.sifr.forge` package. A build from
source produces `target/sifr-crucible.jar` with `dev.sifr.crucible.Main`, and
`bin/sifr-crucible` runs it. Set `CRUCIBLE_JAR` to use a jar from another
location.

Version history: [CHANGELOG.md](CHANGELOG.md).

<p align="center"><picture><source media="(prefers-color-scheme: light)" srcset="assets/brand/lockup-horizontal-light.svg"><img src="assets/brand/lockup-horizontal-dark.svg" alt="Sifr" width="240"></picture><br><sub><a href="https://sifr.is-a.dev/p/crucible/">Crucible</a> · part of <a href="https://sifr.is-a.dev">Sifr</a> · <a href="assets/brand/README.md">Brand assets</a></sub></p>

## License

MIT, copyright 2026 Mohamed Salahy. See [LICENSE](LICENSE).
