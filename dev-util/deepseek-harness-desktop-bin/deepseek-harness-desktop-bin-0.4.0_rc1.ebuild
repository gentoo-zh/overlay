# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CHROMIUM_LANGS="
	af am ar bg bn ca cs da de el en-GB es es-419 et fa fi fil fr gu he hi hr hu
	id it ja kn ko lt lv ml mr ms nb nl pl pt-BR pt-PT ro ru sk sl sr sv sw ta te
	th tr uk ur vi zh-CN zh-TW
"

inherit chromium-2 desktop xdg

# Upstream versions use -rc.N; Gentoo PV uses _rcN.
MY_PV="$(ver_rs 3 - 4 .)"
MY_PN="deepseek-harness"

DESCRIPTION="Official desktop application of DeepSeek Harness (binary package)"
HOMEPAGE="
	https://www.deepseek.com/harness/
	https://github.com/deepseek-ai/deepseek-harness
"
SRC_URI="
	https://download.deepseek.com/dsh-desk/bin/linux-x64/stable/${MY_PN}-${MY_PV}-linux-x86_64.AppImage
"
S="${WORKDIR}/squashfs-root"

LICENSE="MIT MPL-2.0"
# Electron and the bundled Node.js, Python and native modules
LICENSE+="
	Apache-2.0 BSD BSD-2 GPL-3+ gcc-runtime-library-exception-3.1 HPND ISC
	LGPL-2.1+ LGPL-3+ PSF-2 tcltk ZLIB
"
SLOT="0"
KEYWORDS="-* ~amd64"
RESTRICT="strip"

RDEPEND="
	app-accessibility/at-spi2-core:2
	app-crypt/libsecret
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/mesa
	net-print/cups
	sys-apps/dbus
	virtual/libudev
	virtual/zlib
	x11-libs/cairo
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libxcb
	x11-libs/libnotify
	x11-libs/libxkbcommon
	x11-libs/pango
	x11-misc/xdg-utils
"
BDEPEND="dev-util/patchelf"

QA_PREBUILT="opt/${MY_PN}-desktop/*"

src_unpack() {
	cp "${DISTDIR}/${A}" . || die
	chmod +x "${A}" || die
	"./${A}" --appimage-extract >/dev/null || die "appimage-extract failed"
}

src_prepare() {
	default

	# AppRun only adds the old Ubuntu libraries in usr/lib to the search path.
	rm -r AppRun .DirIcon ${MY_PN}.png usr/lib || die

	local modules=resources/app.asar.unpacked/dsh/node_modules
	rm -r "${modules}"/@deepseek-ai/libreoffice-kit/frame-forwarding/prebuilds/{darwin,win32}-* \
		"${modules}"/@deepseek-ai/node-addon-system-linux-x64/bin/musl \
		"${modules}"/@koromix/koffi-linux-x64/musl_x64 || die
	# The addon has an empty RUNPATH entry; its libraries are in the same directory.
	patchelf --set-rpath '$ORIGIN' \
		"${modules}"/sherpa-onnx-linux-x64/sherpa-onnx.node || die

	# _crypt needs libcrypt.so.1. libpython3.so is only for programs that embed
	# Python, and Portage cannot resolve its $ORIGIN dependency.
	local pylib=resources/runtime/primary-runtime/dependencies/python/lib
	rm "${pylib}"/python3.12/lib-dynload/_crypt.*.so "${pylib}"/libpython3.so || die

	sed -i "s/^Exec=AppRun/Exec=${MY_PN}/" ${MY_PN}.desktop || die

	cd locales || die
	chromium_remove_language_paks
}

src_install() {
	# The application sets this desktop file name as its window identity.
	domenu ${MY_PN}.desktop
	doicon -s 1024 usr/share/icons/hicolor/1024x1024/apps/${MY_PN}.png

	local dest=/opt/${MY_PN}-desktop
	dodir "${dest}"
	cp -r . "${ED}${dest}" || die
	rm -r "${ED}${dest}"/{usr,${MY_PN}.desktop} || die
	fperms 4711 "${dest}"/chrome-sandbox
	dosym -r "${dest}"/${MY_PN} /usr/bin/${MY_PN}
}
