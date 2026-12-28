# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.99.0"

BIM_DRAWING_CRATES="https://github.com/OpenAEC-Foundation/open-bim-drawing;841851f55eeaba3d8bb0aa11f55c00ba58e85189;open-bim-drawing-%commit%/crates"
ICED_COMMIT="e307adfb5d29cee660d9af3535a939a72dfe612e"
SOLIDCORE_CRATES="https://github.com/tangency-labs/solidcore;8d13606427d8f54d4acb41d01ad6aee88579283a;solidcore-%commit%/crates"
WINIT_GIT="https://github.com/HakanSeven12/winit;1f77a4b7e54d870417b386a1cad51bef56535c75"

declare -A GIT_CRATES=(
	[acadrust]="https://github.com/hakanaktt/acadrust;487994898f5a89fea33dc9148ddea12d6dd681e4"
	[bim-drawing]="${BIM_DRAWING_CRATES}/bim-drawing"
	[bim-drawing-ifc]="${BIM_DRAWING_CRATES}/bim-drawing-ifc"
	[cad-mesh]="${SOLIDCORE_CRATES}/cad-mesh"
	[cad-nurbs]="${SOLIDCORE_CRATES}/cad-nurbs"
	[cad-values]="${SOLIDCORE_CRATES}/cad-values"
	[dpi]="${WINIT_GIT};winit-%commit%/dpi"
	[ecw2tiff]="https://github.com/itamarwe/ecw2tiff;20aab5cb82c010cf23fbdd37fece1a4c97bd3b9b"
	[iced_aw]="https://github.com/HakanSeven12/iced_aw;cf24e6498265ed6a5f91a8c5b0c92734c0c4c925"
	[ifccad]="https://github.com/OpenAEC-Foundation/ifccad;1124e6561df2e009a5534b88179df75d51fb00c9"
	[opencaddocument]="https://github.com/HakanSeven12/opencaddocument;1f567f0d2d0f875c38209176cda6eebb756a6fc1"
	[opencadgraph]="https://github.com/HakanSeven12/opencadgraph;5e4dc20c50d1280bed312598fb757ecf71513b54"
	[solidcore]="${SOLIDCORE_CRATES}/solidcore"
	[solidcore-blend]="${SOLIDCORE_CRATES}/solidcore-blend"
	[solidcore-convert]="${SOLIDCORE_CRATES}/solidcore-convert"
	[solidcore-failure]="${SOLIDCORE_CRATES}/solidcore-failure"
	[solidcore-kernel]="${SOLIDCORE_CRATES}/solidcore-kernel"
	[solidcore-offset]="${SOLIDCORE_CRATES}/solidcore-offset"
	[solidcore-ops]="${SOLIDCORE_CRATES}/solidcore-ops"
	[solidcore-record]="${SOLIDCORE_CRATES}/solidcore-record"
	[solidcore-step]="${SOLIDCORE_CRATES}/solidcore-step"
	[solidcore-sweep]="${SOLIDCORE_CRATES}/solidcore-sweep"
	[solidcore-tess]="${SOLIDCORE_CRATES}/solidcore-tess"
	[winit]="${WINIT_GIT}"
)

inherit cargo desktop xdg

DESCRIPTION="2D drafting and 3D modeling application with native DWG and DXF support"
HOMEPAGE="https://github.com/HakanSeven12/OpenCADStudio"
SRC_URI="
	https://github.com/HakanSeven12/OpenCADStudio/archive/refs/tags/v${PV}.tar.gz -> ${P}.gh.tar.gz
	https://github.com/HakanSeven12/iced/archive/${ICED_COMMIT}.tar.gz -> iced-${ICED_COMMIT}.gh.tar.gz
	https://github.com/gentoo-zh/gentoo-deps/releases/download/${P}/${P}-crates.tar.xz
	${CARGO_CRATE_URIS}
"
S="${WORKDIR}/OpenCADStudio-${PV}"

LICENSE="GPL-3+"
# Bundled components, fonts and AppStream metadata
LICENSE+="
	0BSD Apache-2.0 BlueOak-1.0.0 Boost-1.0 BSD BSD-2 CC0-1.0 CDLA-Permissive-2.0
	GPL-2+ GPL-3 IJG ISC LGPL-2.1+ MIT MIT-0 MPL-2.0 OFL-1.1 public-domain
	Unicode-3.0 UoI-NCSA ZLIB
"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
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
		media-fonts/liberation-fonts
	)
"

PATCHES=( "${FILESDIR}/${PN}-plugin-abi-lockfile.patch" )

src_prepare() {
	default

	# Point upstream's Cargo patch tables at the unpacked iced and winit forks.
	local iced="${WORKDIR}/iced-${ICED_COMMIT}"
	local winit="${WORKDIR}/winit-${WINIT_GIT#*;}"
	sed -E -i \
		-e "s@^iced = .*${ICED_COMMIT}.*@iced = { path = \"${iced}\" }@" \
		-e "s@^iced_([a-z_]+) = .*${ICED_COMMIT}.*@iced_\\1 = { path = \"${iced}/\\1\" }@" \
		-e "s@^winit = .*${WINIT_GIT#*;}.*@winit = { path = \"${winit}\" }@" \
		Cargo.toml || die

	# Cargo uses local paths, but the plugin ABI fingerprint needs the upstream Git source.
	sed -i.upstream '/^source = "git+/d' Cargo.lock || die
}

src_configure() {
	export ZSTD_SYS_USE_PKG_CONFIG=1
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
