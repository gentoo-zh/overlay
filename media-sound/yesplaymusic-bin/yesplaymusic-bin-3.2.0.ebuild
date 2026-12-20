# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop optfeature xdg

DESCRIPTION="Desktop music player with a plugin system"
HOMEPAGE="https://github.com/qier222/YesPlayMusic"
SRC_URI="https://github.com/qier222/YesPlayMusic/releases/download/v${PV}/YesPlayMusic-${PV}-linux-x64.tar.gz"

S="${WORKDIR}/YesPlayMusic-${PV}-linux-x64"

LICENSE="GPL-3"
# Dependent module licenses
LICENSE+=" Apache-2.0 BSD BSD-2 LGPL-2.1 MIT OFL-1.1"
SLOT="0"
KEYWORDS="-* ~amd64"

RESTRICT="strip"

# The libraries are loaded with dlopen.
RDEPEND="
	sys-libs/glibc
	dev-libs/glib:2
	>=gui-libs/gtk-4.14:4
	media-libs/fontconfig
	media-libs/harfbuzz
	media-video/mpv:0[libmpv]
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/pango
"

QA_PREBUILT="usr/bin/yesplaymusic"

src_install() {
	dobin yesplaymusic
	domenu yesplaymusic.desktop
	newicon -s 512 yesplaymusic.png yesplaymusic.png
}

pkg_postinst() {
	xdg_pkg_postinst
	optfeature "web sign-in" net-libs/webkit-gtk:6
}
