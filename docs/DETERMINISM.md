# The determinism contract

Determinism in Crucible has a precise scope. For one manifest, on one machine,
with the same declared inputs and environment values, the plan, the target
fingerprints, the cache decisions and the report order are a function of the
declaration alone. The installed toolchains remain responsible for producing
the same bytes from the same recipe.

## What a fingerprint covers

Every target fingerprint is a domain-separated SHA-256 Merkle hash under the
domain `sifr-crucible.target.v1`. Each field is length-prefixed before it enters
the hash, so a field boundary cannot be confused with content.

| Field | Included |
|---|---|
| target `id` | exact string |
| `adapter` | exact string |
| `cwd` | normalised relative path |
| resolved command | adapter expansion plus every `argv` element in order |
| declared `outputs` | normalised relative paths in declared order |
| `timeout` | duration |
| input tree | path, length and SHA-256 of every declared file, plus directory markers |
| environment | every allowlisted or adapter-required name that resolves to a value, with that value |
| dependencies | dependency id and dependency fingerprint, transitively |

The input tree is recursive. A declared directory contributes its relative
marker and then every child in filename order. A declared input that does not
exist fails the target before a process starts. A symbolic link anywhere in the
declared input tree is rejected.

## What the fingerprint deliberately excludes

- File modification times, access times, inode numbers, ownership and extended
  attributes. Touching a file or changing its timestamp does not invalidate a
  target.
- Input permission bits. A change from 644 to 755 on an input is invisible to
  the fingerprint.
- The order of targets in the manifest file. Targets are indexed by id.
- The worker count, the completion order of independent targets, and the
  content of the cache.
- Files that no target declares. Undeclared state cannot influence the
  fingerprint because Crucible never reads it.

## What the contract guarantees

1. **A stable plan.** For a given manifest, `plan` and `graph` produce the same
   order on every run. Ready targets are selected by lexicographic id.
2. **A stable fingerprint.** The same declaration and the same input contents
   produce the same fingerprint, independent of mtimes, manifest order and job
   count.
3. **A stable report.** `run` prints results in plan order, not completion
   order, so one job count produces one log sequence.
4. **A hit means verified bytes.** A cache hit requires a matching fingerprint,
   a current `format=2` marker, a recorded hash and mode for every declared
   output, and a blob whose SHA-256 matches its name.
5. **Failure is never cached.** `FAILED` and `TIMEOUT` results publish no entry.
   A later run with the same fingerprint executes again.
6. **A restore is byte and mode exact.** The restored output has the recorded
   bytes and the recorded POSIX permission bits. It does not restore ownership,
   timestamps, extended attributes or symbolic links.
7. **Corruption fails closed.** A malformed entry, a missing blob or a blob with
   the wrong hash fails the target with `cache integrity check failed`. Crucible
   does not silently rebuild over a corrupt entry.

## What the contract does not cover

- **The compiler.** Crucible does not check output bytes against a golden hash.
  A toolchain that embeds a timestamp, a random seed or a host name produces
  different outputs from the same fingerprint. The cache will then restore the
  first successful bytes on every hit, which is reproducible but not necessarily
  what the toolchain would produce on a fresh run.
- **Undeclared inputs.** If a command reads a file, a database or a network
  resource that the manifest does not declare, that state is outside the
  contract. It can change the output without changing the fingerprint.
- **Toolchain identity.** The adapter invokes a name from `PATH`. The binary,
  its version and its standard library are not hashed. Replacing a compiler
  without changing the environment values does not invalidate a cache entry.
- **Cross-machine portability.** Environment values participate in the
  fingerprint. `HOME`, `TMPDIR`, `XDG_CACHE_HOME` and `XDG_CONFIG_HOME` are
  host-specific, so entries are local. Matching values are not enough on their
  own because an unhashed toolchain remains an unverified input.
- **Filesystem metadata.** A restored file does not carry the original owner,
  timestamps, ACLs, extended attributes or symlink structure.
- **Process isolation.** A child process can read and write anything the
  invoking user can reach. Determinism is a statement about the recipe, not a
  security boundary.

## Why the cache is success-only

A failed command can leave partial outputs. Caching those outputs would make a
later run report a hit for a recipe that never completed. Crucible therefore
publishes only after exit code 0. A timeout is treated the same way. The one
exception to "no execution on a hit" is a target with no declared outputs: it
reports `CACHE_HIT` with nothing to restore, because its declared inputs fully
determine its action. Such a target does not execute again while its fingerprint
holds.

## Why output edits do not force a rebuild

Outputs are not part of the target identity. If a build succeeds and a later
edit changes an output file, the next run still matches the fingerprint and
restores the cached bytes. Use `why` to inspect the fingerprint, and remove the
target's cache entry or change a declared input when a rebuild is intended.
