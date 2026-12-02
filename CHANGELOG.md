# Changelog

Notable changes to Crucible. Versions follow Semantic Versioning.

## 0.1.0 - 2026-11-22

First release.

### Added

- Strict version 1 JSON manifests with typed targets, relative working
  directories, declared inputs and outputs, dependencies, environment
  allowlists, explicit argv and timeouts.
- Lexicographic DAG planning with explicit cycle detection.
- Content-addressed, domain-separated target fingerprints covering the recipe,
  input contents, environment values and transitive dependencies.
- Real process execution with bounded output capture and timeout termination.
- Bounded parallel scheduling with plan-order reporting and failure containment.
- A local cache of successful outputs only, with content and POSIX mode
  verification on restore.
- The `plan`, `run`, `graph` and `why` commands.
- Adapters for cmake, ninja, cargo, zig, go, gradle, maven, dotnet, uv, node,
  dart and arbitrary argv.
- `bin/sifr-crucible`, a launcher for the packaged jar.

### Changed

- Renamed the engine from Forge to Crucible across the Java package, Maven
  artifact, jar name, launcher, cache path and fingerprint domain. The v0.1.0
  release assets keep the `sifr-forge-0.1.0` file names and
  `dev.sifr.forge.Main` entry point under which they were published.

### Verified

- Ten of the eleven tool adapters pass a cold build plus a warm cache hit
  against the real toolchain. The Gradle adapter is not part of that matrix.

[0.1.0]: https://github.com/Sifr-Dev/Crucible/releases/tag/v0.1.0
