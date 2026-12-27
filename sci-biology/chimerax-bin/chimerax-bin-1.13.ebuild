# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop multiprocessing optfeature unpacker xdg

DESCRIPTION="Molecular visualization program from UCSF, successor to Chimera"
HOMEPAGE="https://www.rbvi.ucsf.edu/chimerax/"
SRC_URI="ucsf-chimerax_${PV}ubuntu24.04_amd64.deb"
S="${WORKDIR}"

LICENSE="UCSF-ChimeraX"
SLOT="0"
KEYWORDS="-* ~amd64"
RESTRICT="bindist fetch mirror strip"

RDEPEND="
	app-accessibility/at-spi2-core:2
	app-arch/brotli:0/1
	app-arch/zstd:0/1
	app-crypt/mit-krb5
	dev-db/sqlite:3
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/libffi:0/8
	dev-libs/nspr
	dev-libs/nss
	|| (
		dev-libs/openssl-compat:3
		dev-libs/openssl:0/3
	)
	dev-libs/wayland
	media-libs/alsa-lib
	media-libs/fontconfig
	media-libs/freetype
	media-libs/glu
	media-libs/harfbuzz
	media-libs/libglvnd[X]
	media-libs/libpulse
	media-libs/mesa
	net-print/cups
	sys-apps/dbus
	sys-devel/gcc:*[fortran,openmp]
	sys-libs/gdbm:0/6
	sys-libs/ncurses:0/6
	sys-libs/readline:0/8
	virtual/libudev
	virtual/opencl
	virtual/zlib:0/1
	x11-libs/cairo[X]
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3[X]
	x11-libs/libdrm
	x11-libs/libX11
	x11-libs/libxcb
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libxkbcommon[X]
	x11-libs/libxkbfile
	x11-libs/libXrandr
	x11-libs/libXtst
	x11-libs/pango
	x11-libs/xcb-util
	x11-libs/xcb-util-cursor
	x11-libs/xcb-util-image
	x11-libs/xcb-util-keysyms
	x11-libs/xcb-util-renderutil
	x11-libs/xcb-util-wm
	x11-misc/xdg-utils
"

QA_PREBUILT="opt/ucsf-chimerax/*"

# app-arch/bzip2 installs libbz2.so.1.0 with the SONAME libbz2.so.1. The others
# are only loaded by the CUDA plugins of OpenMM and by the Qt eglfs platform.
REQUIRES_EXCLUDE="
	libbz2.so.1.0
	libcuda.so.1 libcufft.so.11 libnvrtc.so.12
	libQt6EglFsKmsGbmSupport.so.6
"

pkg_nofetch() {
	einfo "Accept the license and download ${A} from"
	einfo "  https://www.rbvi.ucsf.edu/chimerax/download.html"
	einfo "then place it in your DISTDIR directory."
}

src_install() {
	local icondir="usr/lib/ucsf-chimerax/share" size

	for size in 16 32 64 128 512; do
		newicon -s ${size} "${icondir}/ChimeraX-icon${size}.png" chimerax.png
	done
	newicon -s scalable "${icondir}/ChimeraX-icon.svg" chimerax.svg

	gunzip usr/share/man/man1/chimerax.1.gz || die
	doman usr/share/man/man1/chimerax.1

	insinto /usr/share/mime/packages
	doins "${FILESDIR}/chimerax.xml"

	make_desktop_entry --eapi9 chimerax -a "-- %F" -n "UCSF ChimeraX" -i chimerax -d chimerax \
		-c "Science;Biology;Chemistry;DataVisualization" \
		-e "GenericName=Molecular Visualization" \
		-e "MimeType=application/x-chimerax-code;application/x-chimerax-session;chemical/x-mmcif;chemical/x-pdb;" \
		-e "PrefersNonDefaultGPU=true" \
		-e "StartupWMClass=ChimeraX"

	dodir /opt
	mv usr/lib/ucsf-chimerax "${ED}/opt/" || die
	# Upstream does this in postinst. The skipped files are Colab notebook
	# snippets and templates, not valid Python.
	"${ED}"/opt/ucsf-chimerax/bin/python3.14 -m compileall -q -j "$(get_makeopts_jobs)" \
		-x '_colab\.py|/colabfold_|\.tmpl\.py' -s "${ED}" -p "${EPREFIX}/" \
		"${ED}/opt/ucsf-chimerax/lib/python3.14" || die
	dosym -r /opt/ucsf-chimerax/bin/ChimeraX /usr/bin/chimerax
}

pkg_postinst() {
	xdg_pkg_postinst
	optfeature "recording movies" "media-video/ffmpeg[x264]"
}
