# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit font

# The full upstream archives are 139 MB to 751 MB, so use the regional
# subset OTF fonts, one archive per region.

SRC_PREFIX="https://github.com/adobe-fonts/source-han-serif/releases/download/${PV}R"

DESCRIPTION="Pan-CJK OpenType/CFF serif font family"
HOMEPAGE="https://github.com/adobe-fonts/source-han-serif"
SRC_URI="
	l10n_ja? ( ${SRC_PREFIX}/12_SourceHanSerifJP.zip -> ${PN}-jp-${PV}.zip )
	l10n_ko? ( ${SRC_PREFIX}/13_SourceHanSerifKR.zip -> ${PN}-kr-${PV}.zip )
	l10n_zh-CN? ( ${SRC_PREFIX}/14_SourceHanSerifCN.zip -> ${PN}-cn-${PV}.zip )
	l10n_zh-TW? ( ${SRC_PREFIX}/15_SourceHanSerifTW.zip -> ${PN}-tw-${PV}.zip )
	l10n_zh-HK? ( ${SRC_PREFIX}/16_SourceHanSerifHK.zip -> ${PN}-hk-${PV}.zip )
"
S="${WORKDIR}"

LICENSE="OFL-1.1"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~loong ~riscv ~x86"

IUSE="l10n_ja l10n_ko +l10n_zh-CN l10n_zh-HK l10n_zh-TW"
REQUIRED_USE="|| ( l10n_ja l10n_ko l10n_zh-CN l10n_zh-HK l10n_zh-TW )"
RESTRICT="binchecks strip"

BDEPEND="app-arch/unzip"

FONT_SUFFIX="otf"

src_install() {
	use l10n_ja && FONT_S="${S}/SubsetOTF/JP" font_src_install
	use l10n_ko && FONT_S="${S}/SubsetOTF/KR" font_src_install
	use l10n_zh-CN && FONT_S="${S}/SubsetOTF/CN" font_src_install
	use l10n_zh-HK && FONT_S="${S}/SubsetOTF/HK" font_src_install
	use l10n_zh-TW && FONT_S="${S}/SubsetOTF/TW" font_src_install
}
