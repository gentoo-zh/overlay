# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )
inherit desktop python-single-r1 systemd udev unpacker xdg

DESCRIPTION="AI voice dictation for desktop applications"
HOMEPAGE="https://www.typeless.com/"
SRC_URI="amd64? ( https://typeless-static.com/desktop-release/Typeless-${PV}-x64.deb )"
S="${WORKDIR}"

LICENSE="all-rights-reserved BSD BSD-2 LGPL-2.1+ MIT"
SLOT="0"
KEYWORDS="-* ~amd64"
IUSE="ibus systemd"
REQUIRED_USE="ibus? ( ${PYTHON_REQUIRED_USE} )"
RESTRICT="bindist mirror strip"

RDEPEND="
	acct-group/input
	app-accessibility/at-spi2-core:2
	app-crypt/libsecret
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	gui-apps/wl-clipboard
	media-libs/alsa-lib
	media-libs/libglvnd
	media-libs/libpulse
	media-libs/mesa[gbm(+)]
	net-print/cups
	sys-apps/dbus
	sys-libs/glibc
	virtual/udev
	x11-libs/cairo
	x11-libs/gtk+:3
	x11-libs/libnotify
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/pango
	x11-misc/xdg-utils
	ibus? (
		${PYTHON_DEPS}
		app-i18n/ibus[introspection]
		$(python_gen_cond_dep 'dev-python/pygobject:3[${PYTHON_USEDEP}]')
	)
	systemd? ( sys-apps/systemd )
"
BDEPEND="dev-util/patchelf"

typeless_dir="opt/Typeless"
input_helper="${typeless_dir}/resources/lib/input-helper/build/linux/x64"

QA_PREBUILT="
	${typeless_dir}/chrome-sandbox
	${typeless_dir}/chrome_crashpad_handler
	${typeless_dir}/libEGL.so
	${typeless_dir}/libGLESv2.so
	${typeless_dir}/libffmpeg.so
	${typeless_dir}/libvk_swiftshader.so
	${typeless_dir}/libvulkan.so.1
	${typeless_dir}/resources/app.asar.unpacked/node_modules/better-sqlite3/bin/linux-x64-148/better-sqlite3.node
	${typeless_dir}/resources/app.asar.unpacked/node_modules/better-sqlite3/build/Release/better_sqlite3.node
	${typeless_dir}/resources/app.asar.unpacked/node_modules/better-sqlite3/build/Release/test_extension.node
	${typeless_dir}/resources/app.asar.unpacked/node_modules/koffi/build/koffi/linux_x64/koffi.node
	${typeless_dir}/resources/lib/context-helper/build/linux/x64/libContextHelper.so
	${typeless_dir}/resources/lib/context-helper/build/linux/x64/libtypeless-runtime.so
	${typeless_dir}/resources/lib/context-helper/build/linux/x64/typeless-atspi-helper
	${input_helper}/libInputHelper.so
	${input_helper}/libLinuxImYieldBridge.so
	${input_helper}/libtypeless-runtime.so
	${input_helper}/typeless-atspi-helper
	${input_helper}/typeless-ibus-engine
	${typeless_dir}/resources/lib/keyboard-helper/build/linux/x64/libKeyboardHelper.so
	${typeless_dir}/resources/lib/keyboard-helper/build/linux/x64/libLinuxImYieldBridge.so
	${typeless_dir}/resources/lib/libopuschunk/build/linux/x64/libopuschunk.so
	${typeless_dir}/resources/lib/libopusenc/build/linux/x64/libopusenc.so
	${typeless_dir}/resources/lib/linux-shared/build/linux/x64/libLinuxImYieldBridge.so
	${typeless_dir}/resources/lib/linux-shared/build/linux/x64/libtypeless-runtime.so
	${typeless_dir}/resources/lib/linux-shared/build/linux/x64/typeless-atspi-helper
	${typeless_dir}/resources/lib/util-helper/build/linux/x64/libUtilHelper.so
	${typeless_dir}/resources/lib/util-helper/build/linux/x64/libtypeless-runtime.so
	${typeless_dir}/resources/lib/util-helper/build/linux/x64/typeless-atspi-helper
	${typeless_dir}/typeless
"

pkg_setup() {
	if use ibus; then
		python-single-r1_pkg_setup
	fi
}

src_prepare() {
	default

	# The helper's only private dependency is shipped beside it.
	patchelf --set-rpath '$ORIGIN' \
		"${typeless_dir}/resources/lib/keyboard-helper/build/linux/x64/libKeyboardHelper.so" || die

	find "${typeless_dir}/resources/lib" -name '*.debug' -type f -delete || die

	# Portage owns updates to this installation.
	rm "${typeless_dir}/resources/app-update.yml" || die

	sed -i -e 's|^Exec=/opt/Typeless/typeless |Exec=typeless |' \
		-e 's|^Categories=.*|Categories=Utility;Accessibility;|' \
		usr/share/applications/typeless.desktop || die

	if use ibus; then
		python_fix_shebang "${input_helper}/typeless-voice-ime"
		sed -n '/^<?xml /,/^<\/component>/p' "${input_helper}/register-voice-ime.sh" |
			sed "s|\${engine_path}|${EPREFIX}/${input_helper}/typeless-voice-ime|g" \
				> "${T}/typeless-voice-ime.xml" || die
		[[ -s ${T}/typeless-voice-ime.xml ]] || die "Missing upstream IBus component template"
	else
		rm "${input_helper}"/{typeless-ibus-engine,typeless-voice-ime,voice_ime_protocol.py,voice_ime_socket_server.py} || die
	fi
}

src_install() {
	dodir /opt
	cp -a "${typeless_dir}" "${ED}/opt/" || die
	fperms 4755 "/${typeless_dir}/chrome-sandbox"
	if use systemd; then
		local file
		for file in typeless-launcher typeless-session typeless-keyboard.service; do
			sed "s|@EPREFIX@|${EPREFIX}|g" "${FILESDIR}/${file}" > "${T}/${file}" || die
		done
		newbin "${T}/typeless-launcher" typeless
		exeinto /usr/libexec
		doexe "${T}/typeless-session"
		systemd_newunit "${T}/typeless-keyboard.service" typeless-keyboard@.service
		dodoc "${FILESDIR}/keyboard-access.md"
		docompress -x "/usr/share/doc/${PF}/keyboard-access.md"
	else
		dosym "../../${typeless_dir}/typeless" /usr/bin/typeless
	fi

	domenu usr/share/applications/typeless.desktop
	local size
	for size in 16 24 32 48 64 128 256 512 1024; do
		doicon -s "${size}" "usr/share/icons/hicolor/${size}x${size}/apps/typeless.png"
	done

	# Ship the uinput setup without the DEB's account and session changes.
	printf '%s%s\n' 'ACTION!="remove", KERNEL=="uinput", SUBSYSTEM=="misc", MODE="0660", ' \
		'GROUP="input", OPTIONS+="static_node=uinput", TAG+="uaccess"' \
		> "${T}/70-typeless-uinput.rules" || die
	udev_dorules "${T}/70-typeless-uinput.rules"

	insinto /usr/lib/modules-load.d
	newins - typeless-uinput.conf <<< "uinput"

	if use ibus; then
		insinto /usr/share/ibus/component
		doins "${T}/typeless-voice-ime.xml"
	fi
}

pkg_postinst() {
	xdg_pkg_postinst
	udev_reload
	if use systemd; then
		elog "For optional per-device keyboard access, see"
		elog "${EROOT}/usr/share/doc/${PF}/keyboard-access.md."
	fi
}

pkg_postrm() {
	xdg_pkg_postrm
	udev_reload
}
