# Verification

Run from a checkout with JDK 25 or newer and Maven 3.10 or newer:

```sh
mvn --batch-mode clean verify
```

On my machine (Temurin JDK 25 and JDK 27, Maven 3.10.0, Linux x86-64) both runs
report `BUILD SUCCESS`, 12 tests, 0 failures, 0 errors, 0 skipped.

The CLI was also run through `bin/sifr-crucible` against
`examples/exec/crucible.json`: the first `run` reported `SUCCEEDED` for both
targets, and the second reported `CACHE_HIT restored verified outputs` for both.

## Where each claim is checked

| Capability | Code | Test |
|---|---|---|
| strict version-1 manifests | `ManifestParser.java`, `Manifest.java` | manifest parsing tests |
| lexicographic DAG and cycle detection | `Dag.java` | `CrucibleTest.deterministicDagAndCycleDetection` |
| content and environment fingerprints | `FingerprintCalculator.java` | `CrucibleTest.inputContentChangesTransitiveFingerprintButMtimeDoesNot` |
| real execution, timeout, interruption | `ProcessExecutor.java` | `CrucibleTest.interruptedExecutionTerminatesChildProcess` |
| bounded parallel scheduling | `CrucibleRunner.java` | `CrucibleTest.parallelExecutionPreservesDependenciesAndOrder`, `CrucibleTest.parallelFailureSkipsTransitiveDependentsAndNeverCaches` |
| verified success-only cache | `LocalCache.java` | `CrucibleTest.realExecutionPublishesAndRestoresOnlySuccessfulOutputs`, `CrucibleTest.corruptCacheIsReportedRatherThanTrusted`, `CrucibleTest.cacheRestorePreservesExecutablePermission` |
| commands | `Main.java` | CLI tests |
| adapters | `Adapters.java`, `examples/` | adapter matrix in `docs/ENGINEERING.md` |

## Adapter coverage

Ten adapters were checked end to end against the real toolchain, cold build plus
warm cache hit: cmake, ninja, cargo, zig, go, maven, dotnet, uv, node and dart,
plus plain argv. The Gradle adapter is unverified because a distribution Gradle differs from
a project wrapper. The scripts in `bench/` record each run as JSON and mark a
missing toolchain `skipped`, never `passed`.
