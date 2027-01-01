# Copyright 2027 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop optfeature pax-utils unpacker xdg

MY_COMMIT="65f5227dc107198b9b1e498aa6e3d16764d57ba7"

DESCRIPTION="Desktop agent application for Grok Bot"
HOMEPAGE="https://grok.com/bot/download"
SRC_URI="
	amd64? (
		https://downloads.cursor.com/grokbot/stable/${MY_COMMIT}/linux/x64/grok-bot_${PV}_amd64.deb
			-> ${P}-amd64.deb
	)
	arm64? (
		https://downloads.cursor.com/grokbot/stable/${MY_COMMIT}/linux/arm64/grok-bot_${PV}_arm64.deb
			-> ${P}-arm64.deb
	)
"
S="${WORKDIR}"

LICENSE="SpaceXAI"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
RESTRICT="bindist mirror strip"

RDEPEND="
	>=app-accessibility/at-spi2-core-2.46.0:2
	app-crypt/libsecret
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/fontconfig
	media-libs/libglvnd
	media-libs/mesa[gbm(+)]
	net-print/cups
	sys-apps/dbus
	virtual/libudev
	x11-libs/cairo
	x11-libs/gtk+:3
	x11-libs/libnotify
	x11-libs/libX11
	x11-libs/libxcb
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libxkbcommon
	x11-libs/libXrandr
	x11-libs/pango
	x11-misc/xdg-utils
"

QA_PREBUILT="opt/grok-bot/*"

src_install() {
	# The updater only runs from "/opt/Grok Bot", so this path leaves updates
	# to Portage.
	dodir /opt
	mv "opt/Grok Bot" "${ED}/opt/${PN}" || die

	fperms 4755 "/opt/${PN}/chrome-sandbox"
	pax-mark m "${ED}/opt/${PN}/${PN}"
	dosym -r "/opt/${PN}/${PN}" "/usr/bin/${PN}"

	domenu usr/share/applications/grok-bot.desktop
	insinto /usr/share/icons
	doins -r usr/share/icons/hicolor
}

pkg_postinst() {
	xdg_pkg_postinst

	optfeature "secret/keyring storage" virtual/secret-service
	optfeature "Git repositories in local tasks" dev-vcs/git
	optfeature "active window detection on X11" x11-misc/xdotool
}
