# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop optfeature unpacker xdg

DESCRIPTION="AI agent IDE for orchestrating coding agents in parallel worktrees"
HOMEPAGE="https://orca.dev https://github.com/stablyai/orca"
SRC_URI="
	amd64? ( https://github.com/stablyai/orca/releases/download/v${PV}/orca-ide_${PV}_amd64.deb )
	arm64? ( https://github.com/stablyai/orca/releases/download/v${PV}/orca-ide_${PV}_arm64.deb )
"
S="${WORKDIR}"

LICENSE="Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD BSD-2 BlueOak-1.0.0
	Boost-1.0 CC-BY-3.0 FFT2D FTL GPL-2-with-font-exception IJG ISC Ispell
	LGPL-2 LGPL-2.1 MIT MPL-1.1 MPL-2.0 PSF-2 Princeton SGI-B-2.0 SunSoft
	Unicode-3.0 Unicode-DFS-2015 Unlicense UoI-NCSA ZLIB all-rights-reserved
	libtiff myspell-en_CA-KevinAtkinson openssl public-domain unRAR"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
RESTRICT="bindist mirror strip"

RDEPEND="
	app-accessibility/at-spi2-core:2
	app-crypt/libsecret
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	dev-libs/wayland
	dev-vcs/git
	media-libs/alsa-lib
	media-libs/mesa[gbm(+)]
	media-libs/vulkan-loader
	net-print/cups
	sys-apps/dbus
	>=sys-libs/glibc-2.28
	virtual/libudev:0/1
	x11-libs/cairo
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libxcb:0/1.12
	x11-libs/libxkbcommon
	x11-libs/pango
	x11-misc/xdg-utils
"

QA_PREBUILT="
	opt/${PN}/chrome-sandbox
	opt/${PN}/chrome_crashpad_handler
	opt/${PN}/lib*.so*
	opt/${PN}/orca-ide
	opt/${PN}/resources/agent-browser-linux-*
	opt/${PN}/resources/bin/journal-file-lock
	opt/${PN}/resources/bin/orca-provider-exec
	opt/${PN}/resources/bin/orca-sidecar
	opt/${PN}/resources/bin/orca-terminal-host
	opt/${PN}/resources/bin/orca-wayland-clipboard
	opt/${PN}/resources/bin/orca-worktree-cow-clone
	opt/${PN}/resources/node_modules/@koromix/koffi-linux-*/linux_*/koffi.node
	opt/${PN}/resources/node_modules/@parcel/watcher-linux-*/watcher.node
	opt/${PN}/resources/node_modules/@transcribe-cpp/linux-*/lib*.so
	opt/${PN}/resources/node_modules/node-pty/build/Release/pty.node
	opt/${PN}/resources/orcad-template/targets/linux-*/bin/orca-provider-exec
	opt/${PN}/resources/orcad-template/targets/linux-*/bin/orca-terminal-host
	opt/${PN}/resources/orcad-template/targets/linux-*/node_modules/@parcel/watcher/watcher.node
	opt/${PN}/resources/orcad-template/targets/linux-*/node_modules/node-pty/build/Release/journal-file-lock
	opt/${PN}/resources/orcad-template/targets/linux-*/node_modules/node-pty/build/Release/pty.node
	opt/${PN}/resources/ripgrep/linux-*/rg
	opt/${PN}/resources/runtime/bun-aot/orca-runtime
"

# Exclude remote SSH/WSL orcad-template target binaries (cross-arch and musl payloads)
# from host ELF REQUIRES/PROVIDES metadata generation.
REQUIRES_EXCLUDE="opt/${PN}/resources/orcad-template/targets/*"
PROVIDES_EXCLUDE="opt/${PN}/resources/orcad-template/targets/*"

src_prepare() {
	default

	# Electron requires glibc; the musl koffi addon is unused and not tracked in orcad-template.json.
	rm -r opt/Orca/resources/node_modules/@koromix/koffi-linux-*/musl_* || die
	# Omit Debian updater metadata and its AppArmor profile hardcoded to /opt/Orca.
	rm opt/Orca/resources/{app-update.yml,package-type,apparmor-profile} || die

	sed -i \
		-e "s|^Exec=/opt/Orca/orca-ide %U$|Exec=${EPREFIX}/opt/${PN}/orca-ide %U|" \
		-e 's|^Keywords=IDE;|Keywords=|' \
		-e 's|x-scheme-handler/orca;x-scheme-handler/orca;|x-scheme-handler/orca;|' \
		usr/share/applications/orca-ide.desktop || die
}

src_install() {
	dodoc opt/Orca/LICENSE.electron.txt opt/Orca/LICENSES.chromium.html
	rm opt/Orca/LICENSE.electron.txt opt/Orca/LICENSES.chromium.html || die

	dodir /opt/${PN}
	cp -a opt/Orca/. "${ED}/opt/${PN}/" || die
	fperms 4711 /opt/${PN}/chrome-sandbox
	dosym -r /opt/${PN}/resources/bin/orca-ide /usr/bin/orca-ide

	domenu usr/share/applications/orca-ide.desktop

	local size
	for size in 16 24 32 48 64 128 256 512; do
		doicon -s ${size} usr/share/icons/hicolor/${size}x${size}/apps/orca-ide.png
	done
}

pkg_postinst() {
	xdg_pkg_postinst
	optfeature "desktop notifications" x11-libs/libnotify
	optfeature "secret storage via system keyring" virtual/secret-service
	optfeature "Wayland clipboard fallback" gui-apps/wl-clipboard
	optfeature "X11 clipboard fallback" x11-misc/xclip
	optfeature "Linux computer-use automation" "dev-python/pygobject app-accessibility/at-spi2-core:2[introspection]"
	optfeature "X11 input automation for computer-use" x11-misc/xdotool
}
