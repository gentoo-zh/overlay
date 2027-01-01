# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.93.1"

inherit cargo cmake xdg

DESCRIPTION="Yet another Japanese IME for IBus and Fcitx 5"
HOMEPAGE="https://github.com/akaza-im/akaza"
SRC_URI="
	https://github.com/akaza-im/akaza/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/gentoo-zh-drafts/akaza/releases/download/v${PV}/${P}-crates.tar.xz
	https://github.com/akaza-im/akaza/releases/download/v${PV}/akaza-default-model.tar.gz
		-> ${P}-default-model.tar.gz
"

LICENSE="MIT"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD-2 BSD MIT MPL-2.0
	Unicode-3.0 ZLIB
"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="fcitx5 +ibus"
REQUIRED_USE="|| ( fcitx5 ibus )"

DEPEND="
	dev-libs/glib:2
	gui-libs/gtk:4
	sys-apps/dbus
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/pango
	fcitx5? ( >=app-i18n/fcitx-5.0.11:5 )
	ibus? ( app-i18n/ibus )
"
RDEPEND="${DEPEND}"
BDEPEND="virtual/pkgconfig"

CMAKE_USE_DIR="${S}/fcitx5-akaza"

src_prepare() {
	if use fcitx5; then
		cmake_src_prepare
	else
		default
	fi
}

src_configure() {
	cargo_src_configure

	if use fcitx5; then
		local mycmakeargs=(
			-DCARGO="${CARGO}"
			-DCARGO_PROFILE=$(usex debug dev release)
		)
		cmake_src_configure
	fi
}

src_compile() {
	cargo_src_compile $(usev ibus '-p ibus-akaza') -p akaza-conf -p akaza-dict -p akaza-data

	if use fcitx5; then
		cargo_env cmake_src_compile
	fi
}

src_test() {
	# these load a MeCab dictionary that upstream downloads separately
	local CARGO_SKIP_TESTS=( tokenizer::vibrato::tests::test )
	cargo_src_test --workspace $(usev !ibus '--exclude ibus-akaza --exclude ibus-sys')
}

src_install() {
	if use ibus; then
		cargo_src_install --path ibus-akaza

		sed -e "s:@BINARY@:${EPREFIX}/usr/bin/ibus-akaza:" -e "s:@DATADIR@:${EPREFIX}/usr/share:" \
			ibus-akaza/akaza.xml.in > akaza.xml || die
		insinto /usr/share/ibus/component
		doins akaza.xml
		insinto /usr/share/ibus-akaza
		doins ibus-akaza/akaza.svg
	fi

	cargo_src_install --path akaza-conf
	cargo_src_install --path akaza-dict
	cargo_src_install --path akaza-data

	if use fcitx5; then
		cargo_env cmake_src_install
	fi

	insinto /usr/share/akaza/romkan
	doins romkan/*.json
	insinto /usr/share/akaza/keymap
	doins keymap/*.json
	insinto /usr/share/akaza/model/default
	doins "${WORKDIR}"/akaza-default-model/*
}
