# Copyright 2026 Mohamed Salahy
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Deterministic local build orchestration for polyglot projects"
HOMEPAGE="https://github.com/Sifr-Dev/Crucible"
SRC_URI="https://github.com/Sifr-Dev/Crucible/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/Crucible-${PV}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE=""

BDEPEND=">=virtual/jdk-25"
RDEPEND=">=virtual/jre-25"
DEPEND="${RDEPEND}"

src_prepare() {
	default

	# The v0.1.0 tag was cut before the engine was renamed from Forge to
	# Crucible. Rename the package, classes, artifact and documentation in the
	# tag tree so this package installs the Crucible command and jar.
	mv src/main/java/dev/sifr/forge src/main/java/dev/sifr/crucible || die
	mv src/test/java/dev/sifr/forge src/test/java/dev/sifr/crucible || die
	mv src/main/java/dev/sifr/crucible/ForgeException.java \
		src/main/java/dev/sifr/crucible/CrucibleException.java || die
	mv src/main/java/dev/sifr/crucible/ForgeRunner.java \
		src/main/java/dev/sifr/crucible/CrucibleRunner.java || die
	mv src/test/java/dev/sifr/crucible/ForgeTest.java \
		src/test/java/dev/sifr/crucible/CrucibleTest.java || die

	find src -name '*.java' -print0 | xargs -0 sed -i \
		-e 's/dev\.sifr\.forge/dev.sifr.crucible/g' \
		-e 's/ForgeException/CrucibleException/g' \
		-e 's/ForgeRunner/CrucibleRunner/g' \
		-e 's/ForgeTest/CrucibleTest/g' || die

	sed -i \
		-e 's/Sifr Forge/Crucible/g' \
		-e 's#Sifr-Dev/Forge#Sifr-Dev/Crucible#g' \
		-e 's/sifr-forge/sifr-crucible/g' \
		-e 's/Forge/Crucible/g' \
		pom.xml README.md || die
	if [[ -f CHANGELOG.md ]]; then
		sed -i \
			-e 's/Sifr Forge/Crucible/g' \
			-e 's/sifr-forge/sifr-crucible/g' \
			-e 's/Forge/Crucible/g' \
			CHANGELOG.md || die
	fi
}

src_compile() {
	mkdir -p build/classes || die
	find src/main/java -name '*.java' -print0 |
		xargs -0 -r javac --release 25 -d build/classes || die
	jar --create --file build/sifr-crucible.jar \
		--main-class dev.sifr.crucible.Main -C build/classes . || die
}

src_install() {
	insinto /usr/share/java/crucible
	doins build/sifr-crucible.jar
	dobin "${FILESDIR}/sifr-crucible"
	dodoc README.md
	if [[ -f CHANGELOG.md ]]; then
		dodoc CHANGELOG.md
	fi
}
