# Packaging

Version: **0.1.0**

Channels: **Debian**, **Fedora**, **openSUSE**, **Gentoo**, **Nix**.

AUR is deliberately not produced, and nothing in this directory has been
submitted to a distribution or attached to a release. Do not tag or publish
from a packaging run.

## Layout

| Channel | Files | Installs |
|---|---|---|
| Debian | `debian/control`, `rules`, `changelog`, `copyright`, `source/format` | jar in `/usr/share/java/crucible/sifr-crucible.jar`, launcher in `/usr/bin/sifr-crucible` |
| Fedora | `fedora/crucible.spec` | same jar and launcher paths |
| openSUSE | `opensuse/crucible.spec` | same jar and launcher paths |
| Gentoo | `gentoo/crucible-0.1.0.ebuild`, `gentoo/Manifest`, `gentoo/files/sifr-crucible` | same jar and launcher paths |
| Nix | `nix/default.nix` | `$out/share/java/crucible/sifr-crucible.jar`, `$out/bin/sifr-crucible` |

The jar is architecture independent. Every channel needs **Java 25 or newer** at
runtime. `bin/sifr-crucible` resolves a jar next to the launcher, then in
`../share/java/crucible/`, then `/usr/share/java/crucible/`, so the same launcher
works in a checkout, under `/usr/bin`, and inside a temporary package root.

## Upstream tag caveat

The only upstream tag is `v0.1.0`, cut before the engine was renamed from Forge
to Crucible. Debian, Fedora, openSUSE and Nix build the current checkout. The
Gentoo ebuild fetches the requested `v0.1.0` tag tarball and applies the rename
in `src_prepare`, so Portage installs the tagged engine under the Crucible name
and jar entry point. When a post-rename tag exists, remove that rename block and
refresh `SRC_URI` and `Manifest` with `ebuild ... manifest`.

The Gentoo source hash is the SHA-256 of
`https://github.com/Sifr-Dev/Crucible/archive/refs/tags/v0.1.0.tar.gz`:

```text
40667f5e862a5484d76331bc126699d2599bbc25d1e64b05c85536cfd1a86c54
```

## Debian

Rebuild from the repository root:

```sh
make -f packaging/debian/rules binary
```

The `.deb` is written to the repository root. The rules file also works in the
standard source-package layout:

```sh
cp -a packaging/debian debian
dpkg-buildpackage -b -uc -us -d
```

Inspect and install into a scratch root:

```sh
dpkg-deb -c sifr-crucible_0.1.0-1_all.deb
dpkg-deb -I sifr-crucible_0.1.0-1_all.deb

root=$(mktemp -d)
mkdir -p "$root/var/lib/dpkg"
: > "$root/var/lib/dpkg/status"
fakeroot dpkg --root="$root" --admindir="$root/var/lib/dpkg" \
  --instdir="$root" --force-not-root --force-depends \
  -i sifr-crucible_0.1.0-1_all.deb
"$root/usr/bin/sifr-crucible" plan examples/exec/crucible.json
"$root/usr/bin/sifr-crucible" run  examples/exec/crucible.json
"$root/usr/bin/sifr-crucible" run  examples/exec/crucible.json
```

## Fedora and openSUSE

Build a source tarball from the checkout, then build either spec:

```sh
mkdir -p ~/rpmbuild/SOURCES
git archive --format=tar.gz --prefix=sifr-crucible-0.1.0/ \
  -o ~/rpmbuild/SOURCES/sifr-crucible-0.1.0.tar.gz HEAD
rpmbuild -bb packaging/fedora/crucible.spec
rpmbuild -bb packaging/opensuse/crucible.spec
rpm -qpl ~/rpmbuild/RPMS/noarch/sifr-crucible-0.1.0-1.noarch.rpm
rpm -qpl ~/rpmbuild/RPMS/noarch/sifr-crucible-0.1.0-0.noarch.rpm
```

Both specs build a `noarch` package from Maven and install the same jar and
launcher paths as Debian.

## Gentoo

The ebuild is written for an overlay under `dev-util/crucible`:

```sh
mkdir -p /var/db/repos/local/dev-util/crucible/files
cp packaging/gentoo/crucible-0.1.0.ebuild /var/db/repos/local/dev-util/crucible/
cp packaging/gentoo/Manifest /var/db/repos/local/dev-util/crucible/
cp packaging/gentoo/files/sifr-crucible \
  /var/db/repos/local/dev-util/crucible/files/
ebuild /var/db/repos/local/dev-util/crucible/crucible-0.1.0.ebuild manifest
emerge -av dev-util/crucible
```

It compiles the main sources directly with `javac --release 25` and creates the
jar with `jar --main-class dev.sifr.crucible.Main`; it does not need Maven or a
network dependency resolver at build time.

## Nix

```sh
nix-build packaging/nix
./result/bin/sifr-crucible plan examples/exec/crucible.json
```

`default.nix` uses this checkout as its default `src`, compiles with JDK 25 and
installs the jar, launcher, README, changelog and licence. Pass `src` to build a
pinned release instead of the checkout:

```sh
nix-build packaging/nix --arg src 'builtins.fetchTarball { url = "..."; sha256 = "..."; }'
```

## Verification state

Verified on this machine with OpenJDK 27.0.1, Maven 3.10.0, dpkg 1.23.11 and
rpm 6.0.1:

- **Debian**: real `.deb` built; `dpkg-deb -c` and `dpkg-deb -I` pass; installed
  into a temporary dpkg root; the installed launcher plans, runs cold and hits
  the cache on the second run against `examples/exec`.
- **Fedora**: real `.rpm` built with `rpmbuild -bb`; `rpm -qpl` lists the jar,
  launcher, docs and licence; extracted with `rpm2cpio`; the installed launcher
  plans, runs cold and hits the cache on the second run.
- **openSUSE**: real `.rpm` built and `rpm -qpl` verified with the same layout
  and launcher smoke test.
- **Gentoo**: ebuild syntax checked with `bash -n`; the ebuild's rename,
  `javac`/`jar` build and install sequence was reproduced by hand and the
  resulting launcher ran the example cold and warm. It was **not** built with
  Portage because this host has no `emerge`/`ebuild`.
- **Nix**: `default.nix` parses with `nix-instantiate --parse` using a temporary
  store. A real build is **pending**: the host has no `nixpkgs` in its Nix
  search path, and the system store is root-owned while `nix-daemon` is
  inactive, so an unprivileged build fails on
  `/nix/var/nix/db/big-lock` with permission denied. Starting the daemon is a
  system service change and was not made.

Build artefacts are not committed. Rebuild them with the commands above.
