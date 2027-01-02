# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop unpacker wrapper xdg

DESCRIPTION="Desktop application for the OpenCode AI coding agent"
HOMEPAGE="https://opencode.ai https://github.com/anomalyco/opencode"
SRC_URI="
	amd64? ( https://opencode.ai/files/bin/${PV}/opencode-desktop-linux-amd64.deb -> ${P}-amd64.deb )
	arm64? ( https://opencode.ai/files/bin/${PV}/opencode-desktop-linux-arm64.deb -> ${P}-arm64.deb )
"
S="${WORKDIR}"

LICENSE="0BSD Apache-2.0 BitstreamVera Boost-1.0 BSD BSD-2 BZIP2 CC-BY-4.0 CC0-1.0
	CDLA-Permissive-2.0 ISC MIT MPL-2.0 OFL-1.1 Unicode-3.0 Unlicense ZLIB"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
RESTRICT="strip"

RDEPEND="
	app-accessibility/at-spi2-core:2
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	dev-libs/wayland
	dev-vcs/git
	media-libs/alsa-lib
	media-libs/fontconfig
	media-libs/mesa[gbm(+)]
	media-libs/vulkan-loader
	net-print/cups
	sys-apps/dbus
	virtual/libudev:0
	x11-libs/cairo
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libxcb
	x11-libs/libxkbcommon[X]
	x11-libs/pango
	x11-misc/xdg-utils
"

QA_PREBUILT="
	opt/${PN}/bin/opencode
	opt/${PN}/share/opencode/opencode-cli
"

src_unpack() {
	unpack_deb ${P}-${ARCH}.deb
}

src_prepare() {
	default
	# The deb installs the client as /usr/bin/opencode, which
	# dev-util/opencode-bin owns.
	sed -i 's|^Exec=/usr/bin/opencode |Exec=opencode-desktop |' usr/share/applications/*.desktop || die
}

src_install() {
	# The client looks for its translations in ../share/<own file name>/i18n
	# and for the CLI in ../share/opencode, so keep the upstream file name.
	exeinto /opt/${PN}/bin
	doexe usr/bin/opencode

	exeinto /opt/${PN}/share/opencode
	doexe usr/share/opencode/opencode-cli
	insinto /opt/${PN}/share/opencode
	doins -r usr/share/opencode/{i18n,opencode-cli.version}

	# Updates are managed by Portage.
	make_wrapper opencode-desktop \
		"env OPENCODE_DISABLE_AUTOUPDATE=1 ${EPREFIX}/opt/${PN}/bin/opencode"

	domenu usr/share/applications/*.desktop

	local size
	for size in 16 22 24 32 48 64 128 256 512; do
		doicon -s ${size} usr/share/icons/hicolor/${size}x${size}/apps/opencode.png
	done
	dodoc usr/share/doc/opencode/{LICENSE,THIRD_PARTY_NOTICES.md}
}
