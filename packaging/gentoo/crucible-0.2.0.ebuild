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
