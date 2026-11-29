# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit font

DESCRIPTION="Pixel font for Latin and CJK, stitched from Ark Pixel and other fonts"
HOMEPAGE="https://github.com/TakWolf/fusion-pixel-font"
SRC_BASE="https://github.com/TakWolf/${PN}/releases/download/${PV}/${PN}"
SRC_URI="
	${SRC_BASE}-8px-monospaced-otf-v${PV}.zip
	${SRC_BASE}-8px-proportional-otf-v${PV}.zip
	${SRC_BASE}-10px-monospaced-otf-v${PV}.zip
	${SRC_BASE}-10px-proportional-otf-v${PV}.zip
	${SRC_BASE}-12px-monospaced-otf-v${PV}.zip
	${SRC_BASE}-12px-proportional-otf-v${PV}.zip
"
S="${WORKDIR}"

LICENSE="OFL-1.1"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~loong ~riscv ~x86"

BDEPEND="app-arch/unzip"

FONT_SUFFIX="otf"
DOCS=( OFL.txt LICENSES )
