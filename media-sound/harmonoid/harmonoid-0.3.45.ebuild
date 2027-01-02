# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop xdg

DESCRIPTION="Plays & manages your music library"
HOMEPAGE="https://harmonoid.com/
	https://github.com/harmonoid/harmonoid
"
MY_PV="${PV/_p/-hotfix}"
BASE_URI="
https://github.com/alexmercerind2/harmonoid-releases/releases/download/v${MY_PV}"
SRC_URI="
	amd64? ( ${BASE_URI}/${PN}-linux-x86_64.tar.gz -> ${P}-amd64.tar.gz )
	arm64? ( ${BASE_URI}/${PN}-linux-aarch64.tar.gz -> ${P}-arm64.tar.gz )
"
S="${WORKDIR}"
# The bundled libmpv statically links FFmpeg, libplacebo, mbedTLS, libxml2,
# mimalloc and zlib; libdartjni is BSD.
LICENSE="PolyForm-Strict-1.0.0 Apache-2.0 BSD LGPL-2.1+ LGPL-3+ MIT ZLIB"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
RESTRICT="bindist mirror"

QA_PREBUILT="usr/share/harmonoid/*"
# libdartjni.so is only loaded for Java interop, which Linux does not use
REQUIRES_EXCLUDE="libjvm.so"

DEPEND="
	app-accessibility/at-spi2-core:2
	dev-libs/glib:2
	dev-libs/wayland
	amd64? ( x11-libs/libX11 )
	media-libs/alsa-lib
	media-libs/fontconfig
	media-libs/harfbuzz
	media-libs/libepoxy
	media-libs/libpulse
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
	x11-libs/pango
"
RDEPEND="
	${DEPEND}
	sys-apps/xdg-desktop-portal
	x11-misc/xdg-user-dirs
"

src_install() {
	# The aarch64 tarball ships the x86-64 build of this library, and no
	# aarch64 object links it.
	if use arm64; then
		rm usr/share/harmonoid/app/lib/libdiscord_partner_sdk.so || die
	fi

	# VCS files of the localizations repository
	rm usr/share/harmonoid/app/data/flutter_assets/assets/localizations/.git{,ignore} || die

	# The launcher prefers builds that the program has downloaded to the home
	# directory. Start the program itself, so updates stay with Portage.
	rm usr/bin/harmonoid usr/share/harmonoid/harmonoid || die

	insinto /usr
	doins -r usr/*

	fperms +x /usr/share/harmonoid/app/harmonoid
	dosym -r /usr/share/harmonoid/app/harmonoid /usr/bin/harmonoid

	for size in 128 256; do
		doicon -s $size \
			usr/share/icons/hicolor/"$size"x"$size"/apps/harmonoid.png
	done
}
