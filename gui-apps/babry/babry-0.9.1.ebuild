# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.89.0"

inherit cargo desktop optfeature xdg

DESCRIPTION="Smart boundary-aware screenshot tool for Linux Wayland and X11"
HOMEPAGE="https://github.com/kregonia/babry"
SRC_URI="
	https://github.com/kregonia/babry/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/gentoo-zh-drafts/babry/releases/download/v${PV}/babry-${PV}-crates.tar.xz
	gui? (
		https://github.com/gentoo-zh/gentoo-deps/releases/download/${P}/${P}-crates.tar.xz -> ${P}-gui-crates.tar.xz
	)
"

LICENSE="Apache-2.0"
# Dependent crate licenses
LICENSE+=" BSD-2 BSD ISC MIT Unicode-3.0 Unlicense"
LICENSE+=" gui? ( Apache-2.0-with-LLVM-exceptions CC0-1.0 MPL-2.0 UoI-NCSA ZLIB )"
SLOT="0"
KEYWORDS="~amd64"

IUSE="+notify gui test"
RESTRICT="!test? ( test )"

# Wayland and X11 support are compiled in; both are pure-Rust protocol
# implementations (SCTK / x11rb) with no runtime libwayland/libX11.
# Runtime external commands used by the native tool:
#   fc-match / fc-list    -> media-libs/fontconfig (features/font.rs)
#   wl-copy / wl-paste    -> gui-apps/wl-clipboard (platform/clipboard.rs, features/clip_pin.rs)
#   notify-send           -> x11-libs/libnotify (main.rs, platform/native_pin.rs)
#   zenity / kdialog      -> optional save-as dialog (platform/native_pin.rs, ui/console)
#   cjxl / cjpeg / magick -> optional JXL/JPG export (features/export.rs)
#   systemd-run           -> optional idle memory limits (core/budget.rs)
#   python3               -> optional OCR/translation engine installers (ui/console)
DEPEND="
	x11-libs/libxkbcommon
	gui? (
		media-libs/freetype
		x11-libs/libxcb:=
		x11-libs/libxkbcommon[X]
	)
"
RDEPEND="
	${DEPEND}
	gui-apps/wl-clipboard
	media-libs/fontconfig
	notify? ( x11-libs/libnotify )
"
BDEPEND="
	virtual/pkgconfig
	test? ( media-fonts/wqy-microhei )
"

# rust does not use *FLAGS from make.conf, silence portage warning
QA_FLAGS_IGNORED="
	usr/bin/${PN}
	usr/bin/${PN}-gui
	usr/share/babry/themes/default/libbabry_hud.so
"

DOCS=( README.md docs/guide.md docs/development.md )

src_prepare() {
	PATCHES=( "${FILESDIR}/${P}-no-auto-desktop.patch" )
	if ! use gui; then
		PATCHES+=( "${FILESDIR}/${P}-cli-only.patch" )
	fi
	default
}

src_compile() {
	export CARGO_TARGET_DIR="${S}/target"
	cargo_src_compile -p babry -p babry-hud-default-plugin
	if use gui; then
		# ui/console is a separate workspace with its own Cargo.lock and a vendored gpui checkout
		cargo_src_compile --manifest-path ui/console/Cargo.toml
	fi
}

src_install() {
	export CARGO_TARGET_DIR="${S}/target"
	dobin "$(cargo_target_dir)/babry"
	if use gui; then
		dobin "$(cargo_target_dir)/babry-gui"
	fi

	insinto /usr/share/babry/themes/default
	doins "$(cargo_target_dir)/libbabry_hud.so"

	newicon -s scalable docs/images/babry-mark.svg io.github.kregonia.Babry.svg
	for size in 16 24 32 48; do
		newicon -s "${size}" "docs/images/tray/${size}.png" io.github.kregonia.Babry.png
	done
	# Always install a desktop entry: upstream's launches the workbench,
	# while USE=-gui gets a CLI variant that starts region capture directly.
	if use gui; then
		domenu ui/console/io.github.kregonia.Babry.desktop
	else
		sed \
			-e 's|^Exec=babry --gui$|Exec=babry|' \
			-e 's|^Actions=Region;Screen;Settings;Daemon;$|Actions=Region;Screen;Daemon;|' \
			-e '/^\[Desktop Action Settings\]$/,/^$/d' \
			ui/console/io.github.kregonia.Babry.desktop \
			> "${T}"/io.github.kregonia.Babry.desktop || die
		domenu "${T}"/io.github.kregonia.Babry.desktop
	fi

	einstalldocs
}

pkg_postinst() {
	xdg_pkg_postinst
	use notify || optfeature "desktop notifications" x11-libs/libnotify
	optfeature "save-as dialog for pinned screenshots" gnome-extra/zenity kde-apps/kdialog
	optfeature "JXL/JPG export" media-libs/libjxl media-libs/libjpeg-turbo media-gfx/imagemagick
	optfeature "OCR engine" app-text/tesseract
	optfeature "OCR and translation engine installers" dev-lang/python
	optfeature "idle memory limits and background daemon" sys-apps/systemd
}
