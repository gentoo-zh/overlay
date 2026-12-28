# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.96.0"

CRATES=""

if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/eval-exec/neomacs.git"
else
	KEYWORDS="~amd64 ~arm64"
	declare -A GIT_CRATES=(
		[arboard]='https://github.com/neomacs-deps/arboard;488ee7bb9d546f1e4d20eff8b3509115a742acaa;arboard-%commit%'
		[cosmic-text]='https://github.com/neomacs-deps/cosmic-text;4d03b839bfbaf87c1a8426059b17208826c88b7f;cosmic-text-%commit%'
		[dpi]='https://github.com/neomacs-deps/winit;a0985aeda26d95824a25a4d41e75affd88cf253d;winit-%commit%/dpi'
		[freetype-sys]='https://github.com/neomacs-deps/freetype-sys;a4eb0a7cf08d9b503bda7d7261c97f8973d34bf1;freetype-sys-%commit%'
		[sctk-adwaita]='https://github.com/neomacs-deps/sctk-adwaita;2cf76b09b5c2044305baa493d9929fe8d5a8856c;sctk-adwaita-%commit%'
		[wgpu-hal]='https://github.com/neomacs-deps/wgpu;c77c2cc6480cb8f2b7f83174ad7404a3e5ba6073;wgpu-%commit%/wgpu-hal'
		[winit-android]='https://github.com/neomacs-deps/winit;a0985aeda26d95824a25a4d41e75affd88cf253d;winit-%commit%/winit-android'
		[winit-appkit]='https://github.com/neomacs-deps/winit;a0985aeda26d95824a25a4d41e75affd88cf253d;winit-%commit%/winit-appkit'
		[winit-common]='https://github.com/neomacs-deps/winit;a0985aeda26d95824a25a4d41e75affd88cf253d;winit-%commit%/winit-common'
		[winit-core]='https://github.com/neomacs-deps/winit;a0985aeda26d95824a25a4d41e75affd88cf253d;winit-%commit%/winit-core'
		[winit-orbital]='https://github.com/neomacs-deps/winit;a0985aeda26d95824a25a4d41e75affd88cf253d;winit-%commit%/winit-orbital'
		[winit-uikit]='https://github.com/neomacs-deps/winit;a0985aeda26d95824a25a4d41e75affd88cf253d;winit-%commit%/winit-uikit'
		[winit-wayland]='https://github.com/neomacs-deps/winit;a0985aeda26d95824a25a4d41e75affd88cf253d;winit-%commit%/winit-wayland'
		[winit-web]='https://github.com/neomacs-deps/winit;a0985aeda26d95824a25a4d41e75affd88cf253d;winit-%commit%/winit-web'
		[winit-win32]='https://github.com/neomacs-deps/winit;a0985aeda26d95824a25a4d41e75affd88cf253d;winit-%commit%/winit-win32'
		[winit-x11]='https://github.com/neomacs-deps/winit;a0985aeda26d95824a25a4d41e75affd88cf253d;winit-%commit%/winit-x11'
		[winit]='https://github.com/neomacs-deps/winit;a0985aeda26d95824a25a4d41e75affd88cf253d;winit-%commit%/winit'
		[zune-core]='https://github.com/neomacs-deps/zune-image;39dd805e32d74b2092405b5da0bec86747f04e34;zune-image-%commit%/crates/zune-core'
		[zune-jpeg]='https://github.com/neomacs-deps/zune-image;39dd805e32d74b2092405b5da0bec86747f04e34;zune-image-%commit%/crates/zune-jpeg'
	)
fi

inherit cargo desktop toolchain-funcs xdg-utils

DESCRIPTION="GPU-powered Emacs fork rewriting Emacs internals in Rust"
HOMEPAGE="https://github.com/eval-exec/neomacs"
if [[ ${PV} != 9999 ]]; then
	SRC_URI="
		https://github.com/eval-exec/neomacs/archive/refs/tags/v${PV}.tar.gz -> ${P}-tag.gh.tar.gz
		https://github.com/gentoo-zh/gentoo-deps/releases/download/${P}/${P}-crates.tar.xz
		${CARGO_CRATE_URIS}
	"
fi

LICENSE="GPL-3+ FDL-1.3+ CC-BY-SA-3.0 CC-BY-SA-4.0 CC-BY-4.0 HPND PCRE PSF-2 unicode W3C"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD-2 BSD Boost-1.0 CDDL
	CDLA-Permissive-2.0 IJG ISC LGPL-3 MIT MPL-2.0 UoI-NCSA Unicode-3.0
	Unicode-DFS-2016 ZLIB
"

# Keep the series literal for readers that parse ebuilds without running Bash.
SLOT="0.0"
IUSE="gui +jit opengl +ssl +terminal +tree-sitter +video vulkan wayland X"
REQUIRED_USE="
	ssl tree-sitter
	gui? ( || ( X wayland ) || ( opengl vulkan ) )
"

RESTRICT="test"

DEPEND="
	>=dev-db/sqlite-3.45.3:3
	dev-libs/glib:2
	media-libs/fontconfig
	media-libs/freetype
	sys-apps/dbus
	sys-libs/ncurses:=
	virtual/zlib:=
	gui? ( video? (
		>=media-libs/gstreamer-1.20:1.0
		>=media-libs/gst-plugins-base-1.20:1.0
	) )
"
# The display backends use dlopen; TTY and batch mode need none of these.
RDEPEND="${DEPEND}
	gui? (
		x11-libs/libxkbcommon[X?]
		opengl? ( media-libs/libglvnd )
		vulkan? ( media-libs/vulkan-loader[X?,wayland?] )
		wayland? ( dev-libs/wayland )
		X? (
			x11-libs/libX11
			x11-libs/libXfixes
			x11-libs/libXi
			x11-libs/libxcb
		)
	)
"
IDEPEND="gui? ( dev-util/desktop-file-utils )"
BDEPEND="
	sys-apps/texinfo
	virtual/pkgconfig
"

QA_FLAGS_IGNORED="usr/bin/neomacsclient usr/libexec/${PN}/${PN}"
DOCS=( README.md )

src_unpack() {
	if [[ ${PV} == 9999 ]]; then
		git-r3_src_unpack
		cd "${S}" || die
		cargo_live_src_unpack
	else
		cargo_src_unpack
	fi
}

src_prepare() {
	default

	# Use the system SQLite rather than the copy bundled by rusqlite.
	sed -i '/^rusqlite = /s/"bundled"//' Cargo.toml || die

	# cargo.eclass redirects Git sources, but not direct [patch.crates-io] entries.
	if [[ ${PV} != 9999 ]]; then
		local crate uri commit dir
		for crate in "${!GIT_CRATES[@]}"; do
			grep -q "^${crate} = { git = " Cargo.toml || continue
			IFS=';' read -r uri commit dir _ <<< "${GIT_CRATES[${crate}]}"
			dir="${WORKDIR}/${dir//%commit%/${commit}}"
			[[ -f ${dir}/Cargo.toml ]] || die "Missing checkout for ${crate}"
			sed -i "s|^${crate} = { git = .*|${crate} = { path = \"${dir}\" }|" Cargo.toml || die
			grep -Fqx "${crate} = { path = \"${dir}\" }" Cargo.toml || die "Missing patch for ${crate}"
		done
	fi

	# xtask checks GStreamer even with --skip-build. Check for its absence
	# in terminal and video-free builds without skipping the pdump stage.
	if ! use gui || ! use video; then
		sed -i -e 's/if !has_gstreamer {/if has_gstreamer {/' \
			-e 's/LinkedGstreamer/NoGstreamer/' crates/xtask/src/fresh_build/mod.rs || die
	fi
}

src_configure() {
	local myfeatures=(
		sqlite
		$(usev jit)
		$(usev terminal neo-term)
		$(use gui && usev video)
	)
	cargo_src_configure --no-default-features
}

src_compile() {
	# The final binary needs the full ncursesw linker set for termcap symbols.
	local ncurses_libs ncurses_link
	ncurses_libs=$("$(tc-getPKG_CONFIG)" --libs ncursesw) || die "failed to query ncursesw libs"
	for ncurses_link in ${ncurses_libs}; do
		RUSTFLAGS+=" -C link-arg=${ncurses_link}"
	done

	cargo_src_compile -p "${PN}"

	# Patch the executable fingerprint before producing the matching pdump.
	cargo_env cargo xtask \
		fresh-build \
		--release \
		--skip-build \
		--bin-dir "$(cargo_target_dir)" \
		--runtime-root "${S}" || die
}

src_install() {
	local target_dir=$(cargo_target_dir)
	local libexec_dir="/usr/libexec/${PN}"
	local runtime_dir="/usr/share/${PN}"

	exeinto "${libexec_dir}"
	doexe "${target_dir}/neomacs"

	insinto "${libexec_dir}"
	doins "${target_dir}/neomacs.pdump"

	# Prefer the selected backend without erasing display variables for child apps.
	local display_arg= gpu_backend=
	if use gui; then
		if ! use wayland; then
			display_arg='[ -z "$DISPLAY" ] || set -- -d "$DISPLAY" "$@"'
		elif ! use X; then
			display_arg='[ -z "$WAYLAND_DISPLAY" ] || [ -n "$WAYLAND_SOCKET" ] || set -- -d "$WAYLAND_DISPLAY" "$@"'
		fi
		if ! use vulkan; then
			gpu_backend='export WGPU_BACKEND="${WGPU_BACKEND:-gl}"'
		elif ! use opengl; then
			gpu_backend='export WGPU_BACKEND="${WGPU_BACKEND:-vulkan}"'
		fi
	else
		display_arg='set -- -nw "$@"'
	fi

	# Load Gentoo site-lisp only when installed. Prepend -l before -L so the
	# aggregate sees every directory and runs before the caller's arguments.
	cat > "${T}/${PN}" <<-EOF || die
		#!/bin/sh
		export NEOMACS_RUNTIME_ROOT="\${NEOMACS_RUNTIME_ROOT:-${EPREFIX}${runtime_dir}}"
		_site_lisp="${EPREFIX}/usr/share/emacs/site-lisp"
		_no_site_lisp=0 _no_site_file=0
		for _a in "\$@"; do
			case "\$_a" in
				-Q|--quick) _no_site_file=1 ;;
				--no-site-lisp) _no_site_lisp=1 ;;
				--no-site-file|-nl) _no_site_file=1 ;;
			esac
		done
		if [ \$_no_site_lisp -eq 0 ] && [ -d "\$_site_lisp" ]; then
			if [ \$_no_site_file -eq 0 ] && [ -f "\$_site_lisp/site-gentoo.el" ]; then
				set -- -l site-gentoo "\$@"
			fi
			for _d in "\$_site_lisp"/*/; do
				[ -d "\$_d" ] && set -- -L "\${_d%/}" "\$@"
			done
			set -- -L "\$_site_lisp" "\$@"
		fi
		${gpu_backend}
		${display_arg}
		exec "${EPREFIX}${libexec_dir}/neomacs" "\$@"
	EOF
	dobin "${T}/${PN}" "${target_dir}/neomacsclient"

	# Preserve byte-compilation order: a newer .el makes the loader warn on .elc.
	insinto "${runtime_dir}"
	insopts -m0644 -p
	doins -r etc info lisp

	if use gui; then
		domenu crates/neomacs-display-runtime/assets/neomacs.desktop
		newicon -s scalable crates/neomacs-display-runtime/assets/window-icon.svg "${PN}.svg"
	fi

	einstalldocs
	dodoc -r docs
}

neomacs_update_caches() {
	if use gui; then
		xdg_desktop_database_update
		xdg_icon_cache_update
	fi
}

pkg_postrm() {
	neomacs_update_caches
}

pkg_postinst() {
	neomacs_update_caches
	elog "Neomacs is experimental and not a drop-in GNU Emacs substitute."
	if use gui && use video; then
		elog "Install GStreamer plugin packages as needed for media formats."
	fi
}
