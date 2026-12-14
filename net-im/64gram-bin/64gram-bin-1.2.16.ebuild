# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop optfeature xdg

DESCRIPTION="Unofficial Telegram Desktop client with extra features (binary package)"
HOMEPAGE="https://github.com/TDesktop-x64/tdesktop"
SRC_URI="
	https://github.com/TDesktop-x64/tdesktop/archive/v${PV}.tar.gz -> tdesktop-x64-${PV}.tar.gz
	amd64? ( https://github.com/TDesktop-x64/tdesktop/releases/download/v${PV}/64Gram_${PV}_linux.zip )
"
S="${WORKDIR}"

LICENSE="GPL-3-with-openssl-exception"
SLOT="0"
KEYWORDS="-* ~amd64"

QA_PREBUILT="
	opt/64gram/64Gram
	opt/64gram/TelegramHelpers/TelegramWidgetHelper
"

RDEPEND="
	dev-libs/glib:2
	>=media-libs/fontconfig-2.13
	media-libs/freetype:2
	virtual/opengl
	x11-libs/cairo
	x11-libs/gtk+:3[X,wayland]
	x11-libs/libX11
	x11-libs/pango
	>=x11-libs/libxcb-1.10
"
BDEPEND="app-arch/unzip"

APP_ID="io.github.tdesktop_x64.TDesktop"

src_prepare() {
	default

	# The client looks its icons up by the desktop file name
	sed -i -e "s/^Icon=org\.telegram\.desktop$/Icon=${APP_ID}/" \
		tdesktop-${PV}/lib/xdg/${APP_ID}.desktop || die
	sed -i -e "s|@CMAKE_INSTALL_FULL_BINDIR@|${EPREFIX}/usr/bin|" \
		tdesktop-${PV}/lib/xdg/${APP_ID}.service || die
}

src_install() {
	# The client runs TelegramHelpers/TelegramWidgetHelper from its own directory
	exeinto /opt/64gram
	doexe 64Gram
	exeinto /opt/64gram/TelegramHelpers
	doexe TelegramHelpers/TelegramWidgetHelper
	dosym -r /opt/64gram/64Gram /usr/bin/64Gram

	insinto /usr/share/64Gram/externalupdater.d
	newins - 64gram-bin <<<"${EPREFIX}/opt/64gram/64Gram"

	local icon_size
	for icon_size in 16 32 48 64 128 256 512; do
		newicon -s "${icon_size}" \
			tdesktop-${PV}/Telegram/Resources/art/icon${icon_size}.png \
			${APP_ID}.png
	done

	local i
	for i in "" "_attention" "_mute"; do
		newicon -s symbolic \
			tdesktop-${PV}/Telegram/Resources/icons/tray_monochrome${i}.svg \
			${APP_ID}${i/_/-}-symbolic.svg
	done

	domenu tdesktop-${PV}/lib/xdg/${APP_ID}.desktop
	insinto /usr/share/dbus-1/services
	doins tdesktop-${PV}/lib/xdg/${APP_ID}.service
}

pkg_postinst() {
	xdg_pkg_postinst
	optfeature "spell checker support" app-text/enchant
	optfeature "mini apps support" net-libs/webkit-gtk
}
