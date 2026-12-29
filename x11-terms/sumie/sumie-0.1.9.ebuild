# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
"

declare -A GIT_CRATES=(
	[naga-types]='https://github.com/Zakkaus/wgpu;391fb61f4c0bec28c8c2a368a5a90f525c2fd1eb;wgpu-%commit%/naga-types'
	[naga]='https://github.com/Zakkaus/wgpu;391fb61f4c0bec28c8c2a368a5a90f525c2fd1eb;wgpu-%commit%/naga'
	[wgpu-hal]='https://github.com/Zakkaus/wgpu;391fb61f4c0bec28c8c2a368a5a90f525c2fd1eb;wgpu-%commit%/wgpu-hal'
	[wgpu-naga-bridge]='https://github.com/Zakkaus/wgpu;391fb61f4c0bec28c8c2a368a5a90f525c2fd1eb;wgpu-%commit%/wgpu-naga-bridge'
	[wgpu-types]='https://github.com/Zakkaus/wgpu;391fb61f4c0bec28c8c2a368a5a90f525c2fd1eb;wgpu-%commit%/wgpu-types'
	[winit]='https://github.com/Zakkaus/winit;2805777e90ba82975fa2ea2f70a85f145d85b356;winit-%commit%'
)

# Matches GHOSTTY_COMMIT in crates/sumie-vt/build.rs, which verifies the archive's SHA-256.
GHOSTTY_COMMIT="108cacb17ed8990840cd14abfce43d8ed8503ca1"
# Zig packages the libghostty-vt build fetches (docs/packaging.md)
declare -A ZBS_DEPENDENCIES=(
	[N-V-__8AAGmZhABbsPJLfbqrh6JTHsXhY6qCaLAQyx25e0XE.tar.gz]='https://deps.files.ghostty.org/highway-66486a10623fa0d72fe91260f96c892e41aceb06.tar.gz'
	[N-V-__8AAHjwMQDBXnLq3Q2QhaivE0kE2aD138vtX2Bq1g7c.tar.gz]='https://deps.files.ghostty.org/oniguruma-1220c15e72eadd0d9085a8af134904d9a0f5dfcbed5f606ad60edc60ebeccd9706bb.tar.gz'
	[N-V-__8AAP5JWgCGP_AD0teWpa4krRvE9VPZzvviGdbmN4jI.tar.gz]='https://deps.files.ghostty.org/wuffs-7411f488fe2e2c205c3d3b3d28638b7356522930.tar.gz'
	[aro-0.0.0-JSD1QtuBNwCASyBtNF3pqTl_W3oAJQGEVyFAtrBSE_Pa.tar.gz]='https://deps.files.ghostty.org/aro-d0c8c4d9c55daa7ef6e40cf0f630a5b5e900989b.tar.gz'
	[translate_c-2.0.0-Q_BUWltOBwBYABF84EUL208pIFeUIwbBs29FmVBaafN5.tar.gz]='https://deps.files.ghostty.org/translate_c-02ff0c523fb92a38939b04d0145c4a9602a74d56.tar.gz'
	[uucode-0.2.0-ZZjBPm6FVgBcY-79AHV8ckQj86z0JwOyVyj89VeZrEiv.tar.gz]='https://deps.files.ghostty.org/uucode-1fb73433bba5d93366c57f23ff2e9d7939746500.tar.gz'
)

RUST_MIN_VER="1.96.0"
ZIG_SLOT="0.17"
ZIG_NEEDS_LLVM=1

inherit zig cargo desktop xdg

DESCRIPTION="GPU terminal emulator built on libghostty-vt"
HOMEPAGE="https://github.com/Zakkaus/sumie"
SRC_URI="
	https://github.com/Zakkaus/sumie/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/gentoo-zh/gentoo-deps/releases/download/${P}/${P}-crates.tar.xz
	https://codeload.github.com/ghostty-org/ghostty/tar.gz/${GHOSTTY_COMMIT}
		-> ghostty-${GHOSTTY_COMMIT}.tar.gz
	${CARGO_CRATE_URIS}
	${ZBS_DEPENDENCIES_SRC_URI}
"

LICENSE="AGPL-3+ OFL-1.1"
# libghostty-vt and its statically linked Zig packages
LICENSE+=" BSD-2 MIT Unicode-3.0 || ( Apache-2.0 BSD ) || ( Apache-2.0 MIT )"
# Dependent crate licenses
LICENSE+=" Apache-2.0 ISC MIT Unicode-3.0 ZLIB"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

# libxkbcommon is linked and the other libraries are opened with dlopen;
# sumie runs tic to compile its terminfo entry on first start.
DEPEND="x11-libs/libxkbcommon"
RDEPEND="
	${DEPEND}
	dev-libs/wayland
	media-libs/fontconfig
	media-libs/libglvnd
	media-libs/vulkan-loader
	sys-libs/ncurses
"
BDEPEND="
	dev-lang/perl
	sys-libs/ncurses
	virtual/pkgconfig
"

QA_FLAGS_IGNORED="usr/bin/${PN}"

pkg_setup() {
	zig_pkg_setup
	rust_pkg_setup
}

src_unpack() {
	cargo_src_unpack
	# As zig_src_unpack does: --save-exact also stores the unpacked package in
	# ZIG_LOCAL_PKG_DIR, without which the zig build run by build.rs reports a
	# hash mismatch
	touch build.zig || die
	local dep
	for dep in "${!ZBS_DEPENDENCIES[@]}"; do
		ezig fetch --save-exact="${dep}" "${DISTDIR}/${dep}" > /dev/null
	done
}

src_prepare() {
	default
	# Cargo ignores cargo.eclass's [patch.'<git url>'] for a git source that
	# [patch.crates-io] introduces, so point those entries at the unpacked forks.
	local crate uri commit dir
	for crate in "${!GIT_CRATES[@]}"; do
		IFS=';' read -r uri commit dir <<< "${GIT_CRATES[${crate}]}"
		dir="${WORKDIR}/${dir//%commit%/${commit}}"
		sed -i "s|^${crate} = { git = \"${uri}\", rev = \"${commit}\" }$|${crate} = { path = \"${dir}\" }|" \
			Cargo.toml || die
		grep -qxF "${crate} = { path = \"${dir}\" }" Cargo.toml || die "no [patch] entry for ${crate}"
	done
}

src_compile() {
	export ZIG="${ZIG_EXE}"
	export SUMIE_GHOSTTY_ARCHIVE="${DISTDIR}/ghostty-${GHOSTTY_COMMIT}.tar.gz"
	cargo_src_compile --bin sumie
}

src_test() {
	local CARGO_SKIP_TESTS=(
		# The sandbox adds its variables to the environment this test compares exactly.
		child_environment_is_exact
	)
	cargo_src_test --workspace
}

src_install() {
	dobin "$(cargo_target_dir)/${PN}"

	dodir /usr/share/terminfo
	tic -x -o "${ED}/usr/share/terminfo" terminfo/xterm-sumie.terminfo || die

	domenu assets/sumie.desktop
	doicon -s scalable assets/icons/hicolor/scalable/apps/sumie.svg
	insinto /usr/share/icons/hicolor/symbolic/apps
	doins assets/icons/hicolor/symbolic/apps/sumie-symbolic.svg

	dodoc README.md
}
