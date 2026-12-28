# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.99.0"

inherit cargo desktop git-r3 xdg

DESCRIPTION="2D drafting and 3D modeling application with native DWG and DXF support"
HOMEPAGE="https://github.com/HakanSeven12/OpenCADStudio"
EGIT_REPO_URI="https://github.com/HakanSeven12/OpenCADStudio.git"
EGIT_BRANCH="main"

LICENSE="GPL-3+"
# Bundled components, fonts and AppStream metadata
LICENSE+="
	0BSD Apache-2.0 BlueOak-1.0.0 BSD BSD-2 CC0-1.0 CDLA-Permissive-2.0
	GPL-2+ GPL-3 IJG ISC LGPL-2.1+ MIT MIT-0 MPL-2.0 OFL-1.1 public-domain
	Unicode-3.0 ZLIB
"
SLOT="0"
IUSE="cups spell test"
# The embedded LFF fonts include files with unresolved redistribution terms.
RESTRICT="bindist mirror !test? ( test )"

DEPEND="
	app-arch/zstd:=
	dev-libs/wayland
	media-libs/fontconfig
	media-libs/freetype:2
	media-libs/libglvnd
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXi
	x11-libs/libXrandr
	x11-libs/libxcb
	x11-libs/libxkbcommon[X]
"
RDEPEND="
	${DEPEND}
	!media-gfx/opencadstudio-bin
	media-libs/vulkan-loader
	sys-apps/xdg-desktop-portal
	x11-libs/libXinerama
	x11-misc/xdg-utils
	cups? ( net-print/cups )
	spell? ( app-text/hunspell )
"
BDEPEND="
	virtual/pkgconfig
	test? (
		app-dicts/myspell-en[l10n_en-US(+)]
		app-text/hunspell
	)
"

src_unpack() {
	git-r3_src_unpack
	cd "${S}" || die
	cargo_live_src_unpack
}

src_configure() {
	export ZSTD_SYS_USE_PKG_CONFIG=1
	cargo_src_configure --frozen
}

src_compile() {
	cargo_src_compile --bin OpenCADStudio
}

src_install() {
	local app_id=io.github.HakanSeven12.OpenCadStudio

	dobin "$(cargo_target_dir)/OpenCADStudio"
	newmenu packaging/OpenCADStudio.desktop "${app_id}.desktop"
	newicon -s scalable assets/logo.svg "${app_id}.svg"
	insinto /usr/share/metainfo
	doins "packaging/${app_id}.metainfo.xml"

	dodoc README.md THIRD_PARTY.md crates/step-export/NOTICE assets/icons/ui/LICENSE-phosphor.txt
}
