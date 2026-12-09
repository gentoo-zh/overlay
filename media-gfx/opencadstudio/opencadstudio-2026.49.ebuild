# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.99.0"

BIM_DRAWING_CRATES="https://github.com/OpenAEC-Foundation/open-bim-drawing;ebd7900cfc43a042a75a3447d309b2c12f3a895a;open-bim-drawing-%commit%/crates"
ICED_COMMIT="e93fabf5630df105f1ed6a33af2d6c59ac18af4b"
SOLIDCORE_CRATES="https://github.com/tangency-labs/solidcore;f607981467a73a0d2858946322e35db7d9c547e5;solidcore-%commit%/crates"
WINIT_GIT="https://github.com/iced-rs/winit;05b8ff17a06562f0a10bb46e6eaacbe2a95cb5ed"

declare -A GIT_CRATES=(
	[acadrust]="https://github.com/hakanaktt/acadrust;a5276862ad93bd522ed52679bb3f2974e3b2985b"
	[bim-drawing]="${BIM_DRAWING_CRATES}/bim-drawing"
	[bim-drawing-ifc]="${BIM_DRAWING_CRATES}/bim-drawing-ifc"
	[cad-values]="${SOLIDCORE_CRATES}/cad-values"
	[cryoglyph]="https://github.com/iced-rs/cryoglyph;53ba3e879539d19ed8162942126a977ec896cc3b"
	[dpi]="${WINIT_GIT};winit-%commit%/dpi"
	[iced_aw]="https://github.com/HakanSeven12/iced_aw;cf24e6498265ed6a5f91a8c5b0c92734c0c4c925"
	[ifccad]="https://github.com/OpenAEC-Foundation/ifccad;d9bc5b2da2d48d587d351cdb2575fdb71ba28610"
	[opencaddocument]="https://github.com/HakanSeven12/opencaddocument;2b9c8db176d2c5145f3eebc1358a75ab90df0cd1"
	[opencadgraph]="https://github.com/HakanSeven12/opencadgraph;5e4dc20c50d1280bed312598fb757ecf71513b54"
	[solidcore]="${SOLIDCORE_CRATES}/solidcore"
	[solidcore-convert]="${SOLIDCORE_CRATES}/solidcore-convert"
	[solidcore-kernel]="${SOLIDCORE_CRATES}/solidcore-kernel"
	[solidcore-ops]="${SOLIDCORE_CRATES}/solidcore-ops"
	[solidcore-record]="${SOLIDCORE_CRATES}/solidcore-record"
	[solidcore-step]="${SOLIDCORE_CRATES}/solidcore-step"
	[solidcore-tess]="${SOLIDCORE_CRATES}/solidcore-tess"
	[winit]="${WINIT_GIT}"
)

inherit cargo desktop xdg

DESCRIPTION="2D drafting and 3D modeling application with native DWG and DXF support"
HOMEPAGE="https://github.com/HakanSeven12/OpenCADStudio"
SRC_URI="
	https://github.com/HakanSeven12/OpenCADStudio/archive/refs/tags/v${PV}.tar.gz -> ${P}.gh.tar.gz
	https://github.com/HakanSeven12/iced/archive/${ICED_COMMIT}.tar.gz -> iced-${ICED_COMMIT}.gh.tar.gz
	https://github.com/tbiorgm/gentoo-deps/releases/download/${P}/${P}-crates.tar.xz
	${CARGO_CRATE_URIS}
"
S="${WORKDIR}/OpenCADStudio-${PV}"

LICENSE="GPL-3+"
# Bundled components, fonts and AppStream metadata
LICENSE+="
	0BSD Apache-2.0 BlueOak-1.0.0 Boost-1.0 BSD BSD-2 CC0-1.0 CDLA-Permissive-2.0
	GPL-2+ GPL-3 ISC LGPL-2.1+ MIT MIT-0 MPL-2.0 OFL-1.1 public-domain
	Unicode-3.0 UoI-NCSA ZLIB
"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="cups spell test"
# The embedded LFF fonts include files with unresolved redistribution terms.
RESTRICT="bindist mirror !test? ( test )"

DEPEND="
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
		media-fonts/liberation-fonts
	)
"

QA_FLAGS_IGNORED="usr/bin/OpenCADStudio"

PATCHES=( "${FILESDIR}/${PN}-plugin-abi-lockfile.patch" )

src_prepare() {
	default

	# Point upstream's two Cargo patch tables at the unpacked iced fork.
	local iced="${WORKDIR}/iced-${ICED_COMMIT}"
	sed -E -i \
		-e "s@^iced = .*${ICED_COMMIT}.*@iced = { path = \"${iced}\" }@" \
		-e "s@^iced_([a-z_]+) = .*${ICED_COMMIT}.*@iced_\\1 = { path = \"${iced}/\\1\" }@" \
		Cargo.toml || die

	# Cargo uses local paths, but the plugin ABI fingerprint needs the upstream Git source.
	sed -i.upstream '/^source = "git+/d' Cargo.lock || die
}

src_configure() {
	cargo_src_configure --frozen
}

src_compile() {
	cargo_src_compile --bin OpenCADStudio
}

src_test() {
	# The PDF embedding test uses the first available family and expects TrueType outlines.
	local -x FONTCONFIG_FILE="${T}/fonts.conf"
	cat > "${FONTCONFIG_FILE}" <<-EOF || die
		<fontconfig>
			<dir>${BROOT}/usr/share/fonts/liberation-fonts</dir>
			<cachedir>${T}/fontconfig</cachedir>
		</fontconfig>
	EOF
	cargo_src_test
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
