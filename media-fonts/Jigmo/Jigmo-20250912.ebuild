# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit font

DESCRIPTION="A free, open-source font containing kanji characters"
HOMEPAGE="https://kamichikoichi.github.io/jigmo/"
SRC_URI="https://kamichikoichi.github.io/jigmo/${P}.zip"
S="${WORKDIR}"

LICENSE="CC0-1.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~loong ~riscv ~x86"

FONT_SUFFIX="ttf"

BDEPEND="app-arch/unzip"
