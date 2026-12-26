# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop xdg

DESCRIPTION="Privacy-focused web browser by Mullvad VPN and the Tor Project (binary package)"
HOMEPAGE="
	https://mullvad.net/browser
	https://github.com/mullvad/mullvad-browser
"
SRC_URI="
	amd64? (
		https://github.com/mullvad/mullvad-browser/releases/download/${PV}/mullvad-browser-linux-x86_64-${PV}.tar.xz
	)
	arm64? (
		https://github.com/mullvad/mullvad-browser/releases/download/${PV}/mullvad-browser-linux-aarch64-${PV}.tar.xz
	)
"

S="${WORKDIR}/mullvad-browser/Browser"

LICENSE="MPL-2.0 Apache-2.0 GPL-3+ MIT OFL-1.1"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
RESTRICT="strip"

RDEPEND="
	|| (
		media-libs/libpulse
		media-sound/apulse
	)
	>=app-accessibility/at-spi2-core-2.46.0:2
	dev-libs/glib:2
	media-libs/alsa-lib
	media-libs/fontconfig
	media-libs/freetype
	media-video/ffmpeg
	sys-apps/dbus
	x11-libs/cairo[X]
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3[X,wayland]
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXcursor
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXi
	x11-libs/libXrandr
	x11-libs/libXrender
	x11-libs/libxcb
	x11-libs/pango
"

QA_PREBUILT="opt/${PN}/*"

src_prepare() {
	default

	# Files of the portable mode, which writes to the installation directory.
	rm -r .config start-mullvad-browser.desktop || die

	# Keep the profile in ~/.mullvad-browser and disable the built-in updater.
	echo "This is a packaged app." > is-packaged-app || die

	# The archive is packed with umask 077.
	chmod -R a+rX . || die
}

src_install() {
	dodir /opt/${PN}
	cp -a . "${ED}/opt/${PN}" || die

	dosym -r /opt/${PN}/start-mullvad-browser /usr/bin/${PN}

	local size
	for size in 16 32 48 64 128; do
		newicon -s ${size} browser/chrome/icons/default/default${size}.png ${PN}.png
	done
	newicon -s scalable browser/chrome/icons/default/about-logo.svg ${PN}.svg

	domenu "${FILESDIR}/${PN}.desktop"
}
