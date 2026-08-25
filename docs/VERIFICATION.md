# Verification

This page records what was executed and what it proved. The suite is the
contract: a claim without a test or a command is not listed here.

## Environment

All numbers and outputs on this page were produced on:

| Item | Value |
|---|---|
| CPU | AMD Ryzen 7 7435HS, 8 cores, 16 threads |
| Memory | 16 GB |
| Kernel | Linux 7.3.6 x86-64 |
| JDK | OpenJDK 27.0.1.1 |
| Maven | 3.10.0 |

The project targets JDK 25 and later. CI runs the same suite on Temurin 25 and
27.

## Test suite

```sh
mvn --batch-mode clean verify
```

Result:

```text
Tests run: 12, Failures: 0, Errors: 0, Skipped: 0
BUILD SUCCESS
```

`mvn -q verify` also exits 0.

| Test | What it proves |
|---|---|
| `deterministicDagAndCycleDetection` | A dependent target follows its dependency; a self-cycle throws |
| `inputContentChangesTransitiveFingerprintButMtimeDoesNot` | Mtime changes leave a dependent fingerprint unchanged; content changes alter it |
| `realExecutionPublishesAndRestoresOnlySuccessfulOutputs` | A successful target is cached and restored; a changed input and recipe rebuild |
| `interruptedExecutionTerminatesChildProcess` | Interrupting the worker removes the child `sleep` process |
| `failedAndTimedOutTargetsAreNeverCached` | Exit 7 is `FAILED`, an expired timeout is `TIMEOUT`, and neither writes an entry |
| `parallelExecutionPreservesDependenciesAndOrder` | Four independent 400 ms targets and a join complete under four workers in less than the sequential floor |
| `parallelFailureSkipsTransitiveDependentsAndNeverCaches` | A failed middle target yields `FAILED` and `SKIPPED` dependents, and only the successful target is cached |
| `sameFingerprintAcrossJobCountsIsDeterministic` | A one-worker run and a four-worker run produce equal fingerprints and plan order |
| `corruptCacheIsReportedRatherThanTrusted` | Overwriting a blob turns a would-be hit into `FAILED` |
| `unspawnableExecutableFailsOnlyThatTargetAndKeepsSiblings` | A missing executable fails that target, leaves an independent sibling running, and skips the dependent |
| `missingDeclaredInputFailsOnlyThatTarget` | An absent declared input is a target-local failure |
| `cacheRestorePreservesExecutablePermission` | Identical bytes share one blob, and a 755 output is still executable after restore |

## Command line

The packaged jar is `target/sifr-crucible.jar`. Its manifest declares
`Main-Class: dev.sifr.crucible.Main`, and `bin/sifr-crucible` executes it with
`java -jar`.

Against `examples/exec/crucible.json`:

```sh
bin/sifr-crucible plan examples/exec/crucible.json
```

```text
generate [exec] /bin/sh -c printf 'generated from declared input\n' > generated.txt -> [generated.txt]
verify [exec] /bin/sh -c cmp generated.txt expected.txt -> []
```

```sh
bin/sifr-crucible run examples/exec/crucible.json
```

```text
generate SUCCEEDED
verify SUCCEEDED
```

Second run:

```sh
bin/sifr-crucible run examples/exec/crucible.json
```

```text
generate CACHE_HIT restored verified outputs
verify CACHE_HIT restored verified outputs
```

`why` against the same manifest:

```sh
bin/sifr-crucible why examples/exec/crucible.json
```

```text
generate fingerprint=80b56284e7a4fe7521a2b7648c66a116531e7a5d4bac90657efdb06f479476c7 inputs=101c08422771f4b670d9c314893184d5b1d8354732b5d059081581da8cd0581b dependencies={}
verify fingerprint=a55c45f037c83a944a8ed35cfbeefac78d4549ff42266f28ebcfde42f50a0407 inputs=df6a9460cf07e413d8a28d63ea4abfacc94ea64e55813b94029af0a3a0c44c1d dependencies={generate=80b56284e7a4fe7521a2b7648c66a116531e7a5d4bac90657efdb06f479476c7}
```

The cache is created at `examples/exec/.crucible/cache` and is ignored by Git.

## Adapter matrix

```sh
mkdir -p target/bench-tmp
TMPDIR="$PWD/target/bench-tmp" bench/adapter-matrix.sh "$PWD/target/adapters.jsonl"
```

Every case runs a real cold build and then a second run that must report
`CACHE_HIT`.

| Adapter | Toolchain on this machine | Result |
|---|---|---|
| `exec` | `/bin/sh` | PASSED |
| `cmake` + `ninja` | CMake 4.5.1, Ninja 1.13.2 | PASSED |
| `cargo` | Cargo 1.100.0 | PASSED |
| `zig` | Zig 0.17.1 | PASSED |
| `go` | Go 1.27.4 | PASSED |
| `maven` | Maven 3.10.0 | PASSED |
| `uv` | uv 0.13.10 | PASSED |
| `node` | Node 26.13.1 | PASSED |
| `dart` | Dart 3.14.1 | PASSED |
| `dotnet` | .NET 10.0.114 | PASSED |

The matrix does not include the `gradle` adapter. That adapter invokes `gradle`
from `PATH`; a project that pins a wrapper version is expressed as an `exec`
target that runs `./gradlew`. Gradle 9.9.0 is installed on this machine, but the
adapter itself is not part of the verified matrix.

## Adapter contract

Every adapter case satisfies the same rules:

- the manifest declares its inputs and outputs;
- the cold run exits 0 and produces the declared output;
- the warm run reports `CACHE_HIT` for the same target;
- a missing toolchain is reported as `skipped` with the reason, never as
  `passed`.

The scripts write one JSON line per case and are safe to rerun. They do not
touch the repository cache.
