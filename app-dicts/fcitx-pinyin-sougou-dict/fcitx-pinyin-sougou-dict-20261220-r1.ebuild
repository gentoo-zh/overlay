# Copyright 2024-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Sougou Pinyin dictionary for Fcitx5 and RIME"
HOMEPAGE="https://github.com/blackteahamburger/fcitx5-pinyin-sougou-dict"
SRC_URI="
	fcitx? (
		https://github.com/blackteahamburger/fcitx5-pinyin-sougou-dict/releases/download/${PV}/sougou.dict
			-> ${P}.dict
	)
	rime? (
		https://github.com/blackteahamburger/fcitx5-pinyin-sougou-dict/releases/download/${PV}/sougou.dict.yaml
			-> ${P}.dict.yaml
	)
"

S="${WORKDIR}"

LICENSE="all-rights-reserved"
SLOT="5"
KEYWORDS="~amd64"
IUSE="+fcitx rime"
REQUIRED_USE="|| ( fcitx rime )"
RESTRICT="bindist mirror"

RDEPEND="
	fcitx? ( app-i18n/fcitx:5 )
	rime? ( || ( app-i18n/ibus-rime app-i18n/fcitx-rime ) )
"

src_install() {
	if use fcitx; then
		insinto /usr/share/fcitx5/pinyin/dictionaries
		newins "${DISTDIR}/${P}.dict" sougou.dict
	fi

	if use rime; then
		insinto /usr/share/rime-data
		newins "${DISTDIR}/${P}.dict.yaml" sougou.dict.yaml
	fi
}
