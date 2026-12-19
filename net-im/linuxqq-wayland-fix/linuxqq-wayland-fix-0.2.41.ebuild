# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit optfeature toolchain-funcs

DESCRIPTION="Wayland fixes for the Linux QQ client (screen sharing, clipboard, screenshots)"
HOMEPAGE="https://github.com/SHORiN-KiWATA/linuxqq-wayland-fix"
SRC_URI="https://github.com/SHORiN-KiWATA/linuxqq-wayland-fix/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

COMMON_DEPEND="
	dev-libs/glib:2
	dev-libs/wayland
	virtual/zlib:=
	x11-libs/libX11
"

RDEPEND="
	${COMMON_DEPEND}
	net-im/tencent-qq
	x11-misc/xdg-utils
"
DEPEND="
	${COMMON_DEPEND}
	media-libs/libpulse
	media-video/pipewire
"
BDEPEND="
	dev-util/wayland-scanner
	virtual/pkgconfig
"

PATCHES=(
	"${FILESDIR}/0001-find_qq-prefer-the-distribution-qq-wrapper.patch"
	"${FILESDIR}/0002-Makefile-respect-LDFLAGS-for-qq-screenshot-helper.patch"
)

src_configure() {
	tc-export CC PKG_CONFIG
}

src_compile() {
	emake VERSION="${PV}" PREFIX="${EPREFIX}/usr"
}

src_install() {
	emake \
		DESTDIR="${D}" \
		DOCDIR="${EPREFIX}/usr/share/doc/${PF}" \
		LIBEXECDIR="${EPREFIX}/usr/lib/${PN}" \
		PREFIX="${EPREFIX}/usr" \
		VERSION="${PV}" \
		install

	rm -r "${ED}"/usr/share/licenses || die
}

pkg_postinst() {
	optfeature "screen sharing through xdg-desktop-portal" sys-apps/xdg-desktop-portal
	elog "A separate desktop entry 'QQ (Wayland Fix)' has been installed."
	elog "To make the regular QQ entry use the fix instead, run as your user:"
	elog "  linuxqq-wayland-fix install"
	elog "Run 'linuxqq-wayland-fix uninstall' before removing this package."
	elog
	elog "已安装独立的「QQ（Wayland修复版）」菜单项。"
	elog "如果希望原来的「QQ」菜单项也启动修复版，请以用户身份运行："
	elog "  linuxqq-wayland-fix install"
	elog "卸载本包前请先运行："
	elog "  linuxqq-wayland-fix uninstall"
}

pkg_prerm() {
	[[ -n ${REPLACED_BY_VERSION} ]] && return
	ewarn "If you ran 'linuxqq-wayland-fix install', run"
	ewarn "  linuxqq-wayland-fix uninstall"
	ewarn "before removing this package; otherwise the per-user QQ desktop"
	ewarn "entry will keep pointing at the removed launcher."
	ewarn
	ewarn "如果运行过 'linuxqq-wayland-fix install'，请在卸载前运行："
	ewarn "  linuxqq-wayland-fix uninstall"
	ewarn "否则用户目录里的 QQ 快捷方式会指向已删除的启动器。"
}
