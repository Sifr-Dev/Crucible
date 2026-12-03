# Changelog

Notable changes to Crucible. Versions follow Semantic Versioning.

## 0.2.0 - 2026-12-03

The first release published under the Crucible name.

### Changed

- Renamed the engine from Forge to Crucible across the Java package
  (`dev.sifr.crucible`), Maven artifact (`sifr-crucible`), jar name, launcher,
  cache path, fingerprint domain and documentation. The v0.1.0 tag and release
  assets predate this rename and keep the `sifr-forge-0.1.0` file names and the
  `dev.sifr.forge.Main` entry point under which they were published.
- Restated the determinism contract as a documented boundary: what a
  fingerprint covers, what the cache verifies on restore, and what Crucible
  deliberately leaves to the underlying toolchain across machines.

### Added

- Ten language adapters verified end to end against their real toolchains with
  a cold build followed by a warm cache hit: cmake, ninja, cargo, zig, go,
  maven, dotnet, uv, node and dart. Gradle and arbitrary argv complete the
  adapter set.
- A tag-driven release workflow that checks the tag against the project
  version, builds and tests the tree, smoke-tests the packaged jar and launcher
  archive, and attaches the jar, the CLI tarball and `SHA256SUMS` to the GitHub
  Release.
- Distribution recipes under `packaging/` for Debian, Fedora, openSUSE, Gentoo
  and Nix, all built from the tagged tree and installing the same jar and
  launcher paths.

## 0.1.0 - 2026-11-22

First release, published as Sifr Forge.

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
- `bin/sifr-forge`, a launcher for the packaged jar.

### Verified

- Ten of the eleven tool adapters pass a cold build plus a warm cache hit
  against the real toolchain. The Gradle adapter is not part of that matrix.

[0.2.0]: https://github.com/Sifr-Dev/Crucible/releases/tag/v0.2.0
[0.1.0]: https://github.com/Sifr-Dev/Crucible/releases/tag/v0.1.0
