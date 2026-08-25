# Architecture

Crucible is a single Java process. A run reads one manifest, builds an immutable
execution plan, computes a fingerprint for each target, and drives the installed
toolchains as child processes. There is no daemon, database, network service or
plugin loader.

```
manifest.json
     |
     v
ManifestParser ---> Manifest ---> BuildPlan (topological order)
                                      |
                                      v
                              FingerprintCalculator
                                      |
                     +----------------+----------------+
                     |                                 |
               LocalCache lookup                  ProcessExecutor
                (hit, miss, corrupt)             (real toolchain)
                     |                                 |
                restore hit                       run and capture
                     |                                 |
                     +----------> publish <------------+
```

## Pipeline

1. **Parse.** `ManifestParser` reads the JSON file, rejects unknown fields, and
   constructs immutable `Target` records. Every path is relative to the
   manifest directory and is normalised before use.
2. **Plan.** `Dag` orders the targets with a lexicographic ready queue and
   detects cycles. `BuildPlan` stores that order plus the reverse dependency
   index.
3. **Select.** With no target names, the plan contains every target. With
   names, `Dag.select` adds each named target and all of its transitive
   dependencies, then filters the global order. Selection never changes the
   relative order of targets.
4. **Fingerprint.** `FingerprintCalculator` walks the declared inputs, builds a
   Merkle hash of the input tree, and combines it with the resolved recipe,
   environment values and dependency fingerprints.
5. **Look up.** `LocalCache` looks for an entry named by the fingerprint. It
   validates the entry marker, the output hashes and the blob contents before
   reporting a hit. A corrupt entry fails the target instead of being trusted.
6. **Execute.** On a miss, `ProcessExecutor` starts the adapter-resolved argv
   in the declared working directory with a rebuilt environment and a timeout.
7. **Publish.** A successful target writes its declared outputs to the local
   content-addressed cache. A failed or timed-out target writes nothing.

## Component map

| Component | Responsibility |
|---|---|
| `Main` | Command line parsing and the `plan`, `run`, `graph` and `why` commands |
| `ManifestParser` | Strict version 1 JSON validation with field-aware errors |
| `Manifest`, `Target` | Immutable build model, path and environment validation |
| `Dag`, `BuildPlan` | Topological order, cycle detection, selection, dependents |
| `FingerprintCalculator` | Recipe, input tree, environment and dependency hashing |
| `CrucibleRunner` | Bounded scheduling, failure containment, result ordering |
| `ProcessExecutor` | Direct argv execution, output drains, timeout termination |
| `LocalCache` | Success-only output cache with content and mode verification |
| `Adapters` | Adapter to argv construction and required toolchain environment |
| `Hashing`, `Json`, `Command`, `ShellDisplay` | Hashing, parsing and display primitives |

## Manifest and target model

A manifest has exactly two root fields: `version`, which must be the number
`1`, and `targets`, a non-empty array. A target has these fields:

| Field | Required | Default | Constraint |
|---|---|---|---|
| `id` | yes | none | `[A-Za-z0-9][A-Za-z0-9._-]{0,127}`, unique |
| `adapter` | yes | none | one of the supported adapters |
| `argv` | yes | none | non-empty string array, no NUL |
| `cwd` | no | `.` | relative, inside the project |
| `dependsOn` | no | `[]` | existing ids, no duplicates, no cycles |
| `inputs` | no | `[]` | relative paths, symlinks rejected |
| `outputs` | no | `[]` | unique relative paths, regular files |
| `timeout` | no | `600s` | seconds with an `s` suffix, at most one day |
| `env` | no | `{}` | valid names, string values, highest precedence |
| `envAllowlist` | no | `["PATH"]` | valid names copied from the parent |

`Manifest` sorts targets by id. The manifest order in the file therefore has no
effect on planning, fingerprinting or reporting.

## Scheduling

`CrucibleRunner` uses indegree scheduling. A target becomes ready when all of
its dependencies in the selected set have succeeded. Ready targets are taken
from a `PriorityQueue`, so the next target is always the lexicographically
smallest ready id.

The worker pool is a fixed set of platform threads. `--jobs N` bounds the number
of child processes in flight. The default is `min(availableProcessors, 8)`.
Platform threads are deliberate: the work is process supervision and blocking
stream drains, and a wide graph must not fork hundreds of compiler processes.

Results are collected as they finish but returned in plan order. A failure marks
only its transitive dependents as `SKIPPED`; independent targets continue. A
target that cannot start, for example because its executable is absent, is a
target-local failure and does not abort the build. Cancellation is different: an
interrupted worker stops the run and propagates the interruption.

## Process execution

`ProcessExecutor` passes argv directly to `ProcessBuilder`. No shell parses or
interpolates a command unless the manifest explicitly names `/bin/sh -c`.

The child environment is cleared and rebuilt from:

1. `PATH`, always;
2. the adapter's required toolchain variables (`HOME`, `XDG_CACHE_HOME`,
   `XDG_CONFIG_HOME`, `TMPDIR`) for every adapter except `exec`;
3. names in `envAllowlist`, copied from the parent when set;
4. explicit `env` entries, which take precedence.

`stdout` and `stderr` are drained on virtual threads and captured up to 1 MiB
each. On timeout, the process and its current descendants are destroyed
forcibly, then the executor waits up to five seconds and reports `TIMEOUT`. On
interruption, the same termination runs, the thread interruption is restored,
and the failure is propagated to the scheduler.

## Cache

The cache lives at `.crucible/cache` under the manifest directory.

- `blobs/<sha256>` stores output bytes. Identical output bytes share one blob.
- `<fingerprint>.properties` stores the target fingerprint, `format=2`, one
  `output.<path>` hash per declared output, and one `mode.<path>` POSIX mode per
  output.

A lookup is a hit only when the entry exists, its fingerprint matches, its
format marker is current, every declared output has a hash and mode, every blob
exists, and every blob's SHA-256 matches its name. A missing entry is a miss. A
malformed entry, a fingerprint mismatch or a bad blob is corruption, and the
target fails with `cache integrity check failed`.

Publishing happens only after a successful exit and only for declared outputs.
Each output must be a regular file. Blobs and entries are written to temporary
files and moved into place atomically, so parallel workers can publish the same
content without corrupting the cache.

The mode is stored per entry because a blob is shared by content. Without that
record, restoring a 755 executable from a blob created by a 644 file would lose
the executable bit.

## Adapters

An adapter turns the manifest `argv` into a complete command. It does not
emulate the underlying build engine.

| Adapter | Command |
|---|---|
| `exec` | `argv` as written |
| `maven` | `mvn` + `argv` |
| `cargo` | `cargo build` + `argv` |
| `go` | `go build` + `argv` |
| `cmake` | `cmake` + `argv` |
| `ninja` | `ninja` + `argv` |
| `zig` | `zig` + `argv` |
| `gradle` | `gradle` + `argv` |
| `dotnet` | `dotnet` + `argv` |
| `uv` | `uv` + `argv` |
| `node` | `node` + `argv` |
| `dart` | `dart` + `argv` |

Because the adapter is only a command builder, configuration steps, lockfiles
and native inputs remain part of the manifest. A CMake configure step is a
target, a lockfile is a declared input, and a project wrapper is an `exec`
target when the wrapper is the contract.

## Failure model

| Status | Meaning |
|---|---|
| `SUCCEEDED` | The command exited 0 and its outputs were published |
| `CACHE_HIT` | The fingerprint matched and verified outputs were restored |
| `FAILED` | The command failed, could not start, or the cache was corrupt |
| `TIMEOUT` | The timeout expired and the process tree was terminated |
| `SKIPPED` | A dependency failed, timed out or was skipped |

`run` exits 0 when every result is `SUCCEEDED` or `CACHE_HIT`, 1 when any result
is `FAILED`, `TIMEOUT` or `SKIPPED`, and 2 for a manifest, argument or CLI error.
