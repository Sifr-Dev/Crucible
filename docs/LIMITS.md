# Limits

Crucible is deliberately narrow. These are the boundaries of the current
implementation, stated so a reader can decide whether the tool fits a project.

## Execution

- One manifest per invocation. There are no includes, imports or generated
  manifests.
- No remote cache, shared cache, distributed execution or worker daemon. Every
  target runs on the machine that invoked Crucible.
- No retry. A target runs once per invocation. A failed target is reported and
  its dependents are skipped.
- No process-group, cgroup, namespace or container isolation. Children run with
  the invoking user's filesystem and network privileges.
- On timeout or interruption Crucible destroys the child and its current
  descendants. A process that daemonises and leaves the process tree can
  outlive the run.
- Two Crucible processes on the same project are not coordinated. Blob and
  entry publication is atomic, but targets can race on the same output files.
- `stdout` and `stderr` are captured up to 1 MiB each. Bytes beyond that are
  discarded.
- The timeout is expressed in whole seconds, is at least 1 second and is at
  most 24 hours. The default is 600 seconds.
- `--jobs` must be a positive integer. The default is
  `min(availableProcessors, 8)`.

## Determinism

- The toolchain is not hashed. Replacing a compiler, SDK or standard library
  without changing an environment value does not invalidate a fingerprint.
- Undeclared inputs are invisible. A command that reads a file, a database, a
  clock, a random source or the network can change its output without changing
  its fingerprint.
- Output bytes are not checked against a golden hash. Crucible verifies that a
  cache restore matches the bytes it stored, not that those bytes are the only
  correct result of the recipe.
- Input permission bits are not part of the fingerprint. A change from 644 to
  755 on an input does not invalidate a target.
- Output edits do not force a rebuild. The next run matches the fingerprint and
  restores the cached bytes.
- A target with no declared outputs reports `CACHE_HIT` and restores nothing.
  It does not execute again while its fingerprint holds.
- Cache entries are machine-local in practice because `HOME`, `TMPDIR`,
  `XDG_CACHE_HOME` and `XDG_CONFIG_HOME` participate in the fingerprint.

## Cache

- Success only. `FAILED` and `TIMEOUT` results are never published.
- No expiry, size limit or eviction policy. Delete `.crucible/cache` while no
  run is active to reclaim the space.
- Restore reproduces bytes and POSIX permission bits. It does not reproduce
  ownership, timestamps, ACLs, extended attributes or symbolic links.
- The cache format is `format=2`. Entries without that marker are treated as a
  miss and rebuilt.
- Corruption fails closed. A malformed entry or a blob whose hash does not
  match fails the target instead of triggering a rebuild.
- Declared outputs must be regular files inside the project. Symlinks and
  special files are rejected at publish time.

## Paths and manifests

- Inputs and outputs must be relative paths inside the manifest directory.
  Absolute paths and `..` escapes are rejected.
- Symbolic links in declared inputs are rejected, including inside a declared
  directory.
- The manifest is strict version 1. Unknown fields, duplicate target ids,
  duplicate dependencies, duplicate outputs, invalid environment names and
  missing required fields are errors.
- Target ids are limited to 128 characters and the defined character class.
- A declared input that does not exist fails the target before it starts.
- A declared output that is not produced fails the target after the command
  exits 0.

## Toolchains and adapters

- Crucible does not install, manage or pin toolchains. It invokes names from
  `PATH`.
- An adapter only builds argv. It does not read a build file, resolve a
  dependency graph or discover inputs. Configuration steps, lockfiles and
  native inputs must be declared.
- The `gradle` adapter invokes `gradle` from `PATH`. Projects that pin a wrapper
  version should use an `exec` target that runs `./gradlew`.
- The adapter matrix verifies ten tool adapters plus arbitrary argv. The
  `gradle` adapter is not part of that matrix.
- The child environment contains only `PATH`, the adapter's required toolchain
  variables, the target allowlist and explicit `env`. A tool that needs another
  variable must have it allowlisted.

## Platform

- The verification record covers Linux x86-64 with JDK 25 and JDK 27.
- POSIX permission restore is skipped on filesystems without POSIX support. The
  entry records `n/a` for the mode in that case.
- The build requires JDK 25 or newer because the project compiles with
  `--release 25`.
- There is no system installer, package or service unit. A run needs the jar and
  a JDK.

## Security

- A manifest is executable code. Run manifests you trust.
- There is no sandbox, syscall policy, privilege separation or seccomp profile.
- The cache detects accidental corruption by hashing content. It is not a
  defence against an actor who can rewrite both a blob and its entry.
