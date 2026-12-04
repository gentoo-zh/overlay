# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop unpacker xdg

DESCRIPTION="Desktop client for Lumo, Proton's privacy-first AI assistant"
HOMEPAGE="
	https://lumo.proton.me/
	https://github.com/ProtonLumo/lumo-desktop
"
SRC_URI="https://lumo.protondownload.com/linux/${PV}/Lumo_${PV}_amd64.deb"
S="${WORKDIR}"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="-* ~amd64"

RDEPEND="
	dev-libs/glib:2
	dev-libs/libayatana-appindicator
	net-libs/libsoup:3.0
	net-libs/webkit-gtk:4.1
	sys-apps/dbus
	>=sys-libs/glibc-2.34
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
"

QA_PREBUILT="usr/bin/lumo-desktop"

src_install() {
	dobin usr/bin/lumo-desktop
	domenu usr/share/applications/lumo.desktop

	local size
	for size in 32 128; do
		doicon -s ${size} usr/share/icons/hicolor/${size}x${size}/apps/lumo-desktop.png
	done
	doicon -s 256 usr/share/icons/hicolor/256x256@2/apps/lumo-desktop.png
}
