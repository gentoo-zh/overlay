# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.99.0"

ICED_COMMIT="7e0b63026af00a35f9e79d7f87d52645ad9f3a5b"
SOLIDCORE_CRATES="https://github.com/tangency-labs/solidcore;8d1db5092898f2f7a8e51ca631b390e8365dea5a;solidcore-%commit%/crates"
WINIT_GIT="https://github.com/iced-rs/winit;05b8ff17a06562f0a10bb46e6eaacbe2a95cb5ed"

declare -A GIT_CRATES=(
	[acadrust]="https://github.com/hakanaktt/acadrust;b4406bf5f00f113e8580e32c3ff8095b1d1bf322"
	[cryoglyph]="https://github.com/iced-rs/cryoglyph;53ba3e879539d19ed8162942126a977ec896cc3b"
	[dpi]="${WINIT_GIT};winit-%commit%/dpi"
	[iced_aw]="https://github.com/HakanSeven12/iced_aw;cf24e6498265ed6a5f91a8c5b0c92734c0c4c925"
	[ifccad]="https://github.com/OpenAEC-Foundation/ifccad;207a5ad6f24f73e1e53d994d4c3ac52d1e616ab7"
	[opencaddocument]="https://github.com/HakanSeven12/opencaddocument;8f6f3c746c73477e59e4b27aadf9999e374c6418"
	[opencadgraph]="https://github.com/HakanSeven12/opencadgraph;5e4dc20c50d1280bed312598fb757ecf71513b54"
	[solidcore]="${SOLIDCORE_CRATES}/solidcore"
	[solidcore-convert]="${SOLIDCORE_CRATES}/solidcore-convert"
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

PATCHES=(
	"${FILESDIR}/${P}-plugin-abi-lockfile.patch"
	"${FILESDIR}/${P}-rotate-action-class.patch"
)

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
