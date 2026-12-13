# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop optfeature pax-utils xdg

DESCRIPTION="WorkBuddy Desktop - AI Agent Desktop Application"
HOMEPAGE="https://www.workbuddy.cn"

MY_P="WorkBuddy-linux-x64-deb-5.11.8.45417984-2cb2a2cb"
SRC_URI="https://download.codebuddy.cn/workbuddy/saas/linux-x64-deb/WorkBuddy-linux-x64-deb-5.11.8.45417984-2cb2a2cb.deb"
S="${WORKDIR}"

LICENSE="Workbuddy-EULA"
SLOT="0"
KEYWORDS="-* ~amd64"
RESTRICT="bindist mirror strip"

# Literal $ORIGIN-relative NEEDED entries that resolve against bundled
# libraries in the same directory; scanelf cannot expand $ORIGIN in REQUIRES.
REQUIRES_EXCLUDE="\$ORIGIN/../lib/libpython3.13.so.1.0"

RDEPEND="
	>=app-accessibility/at-spi2-core-2.46.0
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/libglvnd
	media-libs/mesa
	net-print/cups
	sys-apps/dbus
	sys-apps/util-linux
	virtual/libudev
	virtual/zlib
	x11-libs/cairo
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libXScrnSaver
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libXtst
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/pango
	x11-misc/xdg-utils
"

# 已逐项审计的预编译 ELF（仅目标架构），见 prebuilt-binaries.md
QA_PREBUILT="
	opt/WorkBuddy/chrome-sandbox
	opt/WorkBuddy/chrome_crashpad_handler
	opt/WorkBuddy/libEGL.so
	opt/WorkBuddy/libGLESv2.so
	opt/WorkBuddy/libffmpeg.so
	opt/WorkBuddy/libvk_swiftshader.so
	opt/WorkBuddy/libvulkan.so.1
	opt/WorkBuddy/resources/app.asar.unpacked/cli/node_modules/@lydell/node-pty-linux-x64/prebuilds/linux-x64/pty.node
	opt/WorkBuddy/resources/app.asar.unpacked/cli/vendor/genie-trash/linux-x64
	opt/WorkBuddy/resources/app.asar.unpacked/cli/vendor/ripgrep/x64-linux/rg
	opt/WorkBuddy/resources/app.asar.unpacked/cli/vendor/ripgrep/x64-linux/ripgrep.node
	opt/WorkBuddy/resources/app.asar.unpacked/cli/vendor/sandbox/5.11.8/betterleaks
	opt/WorkBuddy/resources/app.asar.unpacked/cli/vendor/sandbox/5.11.8/sandbox-center
	opt/WorkBuddy/resources/app.asar.unpacked/cli/vendor/sandbox/5.11.8/sandbox-cli
	opt/WorkBuddy/resources/app.asar.unpacked/cli/vendor/sandbox/5.11.8/sandbox-cli-gc
	opt/WorkBuddy/resources/app.asar.unpacked/cli/vendor/sandbox/5.11.8/wb-bridge
	opt/WorkBuddy/resources/app.asar.unpacked/cli/vendor/wecom-cli/wecom-cli
	opt/WorkBuddy/resources/app.asar.unpacked/node_modules/@ban-dal/os-bridge-linux-x64-gnu/os-bridge.linux-x64-gnu.node
	opt/WorkBuddy/resources/app.asar.unpacked/node_modules/@genie/agent-harness/cli/vendor/genie-trash/linux-x64
	opt/WorkBuddy/resources/app.asar.unpacked/node_modules/@genie/agent-harness/cli/vendor/ripgrep/x64-linux/rg
	opt/WorkBuddy/resources/app.asar.unpacked/node_modules/@genie/agent-harness/cli/vendor/ripgrep/x64-linux/ripgrep.node
	opt/WorkBuddy/resources/app.asar.unpacked/node_modules/@genie/im-channels-native/build/Release/im_channels_native.node
	opt/WorkBuddy/resources/app.asar.unpacked/node_modules/@genie/im-channels-native/build/Release/lib/libImSDK.so
	opt/WorkBuddy/resources/app.asar.unpacked/node_modules/@lydell/node-pty-linux-x64/prebuilds/linux-x64/pty.node
	opt/WorkBuddy/resources/app.asar.unpacked/node_modules/@tencent/qimei-node/build/Release/qimei.node
	opt/WorkBuddy/resources/app.asar.unpacked/node_modules/@tencent/tencent-docs-ai-engine/bin/linux-x64/editor_sdk
	opt/WorkBuddy/resources/app.asar.unpacked/node_modules/koffi/build/koffi/linux_x64/koffi.node
	opt/WorkBuddy/resources/app.asar.unpacked/node_modules/node-pty/build/Release/pty.node
	opt/WorkBuddy/resources/app.asar.unpacked/resources/extensions/workbuddy-baas-v2/node_modules/esbuild/bin/esbuild
	opt/WorkBuddy/resources/app.asar.unpacked/resources/extensions/workbuddy-baas-v2/node_modules/esbuild/node_modules/@esbuild/linux-x64/bin/esbuild
	opt/WorkBuddy/resources/app.asar.unpacked/resources/im-backend-cmd/im-napi.node
	opt/WorkBuddy/resources/app.asar.unpacked/resources/plugins/workbuddy-builtin/mcps/agently-cli/bin/agently-cli
	opt/WorkBuddy/resources/runtime/node/bin/node
	opt/WorkBuddy/resources/runtime/python/bin/python3.13
	opt/WorkBuddy/resources/runtime/python/lib/itcl4.3.5/libtcl9itcl4.3.5.so
	opt/WorkBuddy/resources/runtime/python/lib/libpython3.13.so.1.0
	opt/WorkBuddy/resources/runtime/python/lib/libpython3.so
	opt/WorkBuddy/resources/runtime/python/lib/libtcl9.0.so
	opt/WorkBuddy/resources/runtime/python/lib/libtcl9tk9.0.so
	opt/WorkBuddy/resources/runtime/python/lib/python3.13/lib-dynload/_ctypes_test.cpython-313-x86_64-linux-gnu.so
	opt/WorkBuddy/resources/runtime/python/lib/python3.13/lib-dynload/_dbm.cpython-313-x86_64-linux-gnu.so
	opt/WorkBuddy/resources/runtime/python/lib/python3.13/lib-dynload/_tkinter.cpython-313-x86_64-linux-gnu.so
	opt/WorkBuddy/resources/runtime/python/lib/thread3.0.4/libtcl9thread3.0.4.so
	opt/WorkBuddy/workbuddy
"

src_unpack() {
	mkdir -p "${S}" || die
	pushd "${S}" > /dev/null || die
	ar x "${DISTDIR}/${MY_P}.deb" || die "failed to unpack deb"
	local tarball
	for tarball in data.tar.*; do
		[[ -f ${tarball} ]] && break
	done
	[[ -f ${tarball} ]] || die "no data.tar member in deb"
	tar -xf "${tarball}" || die
	rm -f -- data.tar.* control.tar.* debian-binary || die
	popd > /dev/null || die
}

src_install() {
	local dest="/opt/WorkBuddy"
	dodir "${dest}"
	cp -a "${S}/opt/WorkBuddy/." "${ED}${dest}/" || die

	# Drop foreign-ABI prebuilt ELFs: this profile cannot load them and their
	# NEEDED entries (foreign loader / libc) are unresolvable; x64 variants remain.
	rm -f "${ED}${dest}/resources/app.asar.unpacked/node_modules/@lydell/node-pty-linux-arm64/prebuilds/linux-arm64/pty.node" || die
	rm -f "${ED}${dest}/resources/app.asar.unpacked/node_modules/koffi/build/koffi/musl_x64/koffi.node" || die

	# Electron/Chromium setuid sandbox
	fperms 4711 "${dest}/chrome-sandbox"
	pax-mark m "${ED}${dest}/chrome-sandbox"

	pax-mark m "${ED}/opt/WorkBuddy/workbuddy"
	dosym -r "/opt/WorkBuddy/workbuddy" "/usr/bin/workbuddy"

	domenu "${S}/usr/share/applications/workbuddy.desktop"
	local sz
	[[ -f "${S}/usr/share/icons/hicolor/16x16/apps/workbuddy.png" ]] \
		&& doicon -s 16x16 "${S}/usr/share/icons/hicolor/16x16/apps/workbuddy.png"
	[[ -f "${S}/usr/share/icons/hicolor/24x24/apps/workbuddy.png" ]] \
		&& doicon -s 24x24 "${S}/usr/share/icons/hicolor/24x24/apps/workbuddy.png"
	[[ -f "${S}/usr/share/icons/hicolor/32x32/apps/workbuddy.png" ]] \
		&& doicon -s 32x32 "${S}/usr/share/icons/hicolor/32x32/apps/workbuddy.png"
	[[ -f "${S}/usr/share/icons/hicolor/48x48/apps/workbuddy.png" ]] \
		&& doicon -s 48x48 "${S}/usr/share/icons/hicolor/48x48/apps/workbuddy.png"
	[[ -f "${S}/usr/share/icons/hicolor/64x64/apps/workbuddy.png" ]] \
		&& doicon -s 64x64 "${S}/usr/share/icons/hicolor/64x64/apps/workbuddy.png"
	[[ -f "${S}/usr/share/icons/hicolor/96x96/apps/workbuddy.png" ]] \
		&& doicon -s 96x96 "${S}/usr/share/icons/hicolor/96x96/apps/workbuddy.png"
	[[ -f "${S}/usr/share/icons/hicolor/128x128/apps/workbuddy.png" ]] \
		&& doicon -s 128x128 "${S}/usr/share/icons/hicolor/128x128/apps/workbuddy.png"
	[[ -f "${S}/usr/share/icons/hicolor/256x256/apps/workbuddy.png" ]] \
		&& doicon -s 256x256 "${S}/usr/share/icons/hicolor/256x256/apps/workbuddy.png"
	[[ -f "${S}/usr/share/icons/hicolor/512x512/apps/workbuddy.png" ]] \
		&& doicon -s 512x512 "${S}/usr/share/icons/hicolor/512x512/apps/workbuddy.png"

	# dodoc "${S}/opt/WorkBuddy/resources/app.asar.unpacked/resources/plugins/workbuddy-builtin/builtin-plugins/tencent-docs-plugin/skills/library-office-edit/doc/edit.md"  # 如需要请取消注释
	# dodoc "${S}/opt/WorkBuddy/resources/app.asar.unpacked/resources/plugins/workbuddy-builtin/builtin-plugins/tencent-docs-plugin/skills/tencent-docs/doc/create.md"  # 如需要请取消注释
	# dodoc "${S}/opt/WorkBuddy/resources/app.asar.unpacked/resources/plugins/workbuddy-builtin/builtin-plugins/tencent-docs-plugin/skills/tencent-docs/doc/doc_format/README.md"  # 如需要请取消注释
}

pkg_postinst() {
	xdg_pkg_postinst
	optfeature "keyring / secret storage" "app-crypt/libsecret"
	optfeature "system tray (AppIndicator)" "dev-libs/libayatana-appindicator"
	optfeature "system tray (dbusmenu)" "dev-libs/libdbusmenu"
	optfeature "desktop notifications" "x11-libs/libnotify"
}
