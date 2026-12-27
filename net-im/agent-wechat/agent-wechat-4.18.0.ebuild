# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.93.1"

DESCRIPTION="Native WeChat client, CLI and local hub for scripts and AI agents"
HOMEPAGE="https://github.com/thisnick/agent-wechat"

CRATES=""

inherit cargo shell-completion systemd

SRC_URI="
	https://github.com/thisnick/agent-wechat/archive/refs/tags/v${PV}.tar.gz
		-> ${P}.tar.gz
	https://github.com/gentoo-zh/gentoo-deps/releases/download/${P}/${P}-crates.tar.xz
"

S="${WORKDIR}/agent-wechat-${PV}/packages/native-client-rust"

LICENSE="MIT"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 BSD CDLA-Permissive-2.0 Clear-BSD ISC MIT MPL-2.0 Unicode-3.0 ZLIB
"
SLOT="0"
KEYWORDS="~amd64"

RESTRICT="test"

DEPEND="dev-libs/openssl:="
RDEPEND="
	${DEPEND}
	media-libs/libpulse
	media-video/ffmpeg[x264,x265]
"
BDEPEND="
	dev-build/cmake
	virtual/pkgconfig
"

src_compile() {
	export OPENSSL_NO_VENDOR=1
	cargo_src_compile --locked -p wx-native

	local shell
	for shell in bash zsh fish; do
		"$(cargo_target_dir)/wx" completions "${shell}" > "wx.${shell}" || die
	done
}

src_install() {
	dobin "$(cargo_target_dir)/wx"

	newbashcomp wx.bash wx
	newzshcomp wx.zsh _wx
	dofishcomp wx.fish

	dodoc "${WORKDIR}/${P}/LICENSE" \
		"${WORKDIR}/${P}/packages/cli/THIRD_PARTY_NOTICES.txt"

	systemd_douserunit "${FILESDIR}"/agent-wechat.service
}

pkg_postinst() {
	elog "Start the Agent WeChat user service as the target user, not root:"
	elog "  systemctl --user daemon-reload"
	elog "  systemctl --user enable --now agent-wechat"
	elog "Create and sign in an account with:"
	elog "  wx accounts create --alias me"
	elog "  wx --account me auth login"
	elog "Accounts and the API token live in ~/.local/share/agent-wechat."
}
