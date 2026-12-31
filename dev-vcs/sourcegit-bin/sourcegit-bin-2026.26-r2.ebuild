# Copyright 2024-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop unpacker xdg

DESCRIPTION="Opensource Git GUI client"
HOMEPAGE="https://github.com/sourcegit-scm/sourcegit"
SRC_URI="
	amd64? ( https://github.com/sourcegit-scm/sourcegit/releases/download/v${PV}/sourcegit_${PV}-1_amd64.deb )
	arm64? ( https://github.com/sourcegit-scm/sourcegit/releases/download/v${PV}/sourcegit_${PV}-1_arm64.deb )
"

S="${WORKDIR}"
LICENSE="MIT"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
RESTRICT="strip"

QA_PREBUILT="
	/opt/sourcegit/libHarfBuzzSharp.so
	/opt/sourcegit/libSkiaSharp.so
	/opt/sourcegit/libonigwrap.so
	/opt/sourcegit/sourcegit
"

RDEPEND="
	!dev-vcs/sourcegit
	dev-libs/icu
	dev-libs/openssl
	dev-vcs/git
	media-libs/fontconfig
	x11-libs/libICE
	x11-libs/libSM
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXi
	x11-libs/libXrandr
	x11-misc/xdg-utils
"

src_install(){
	insinto /opt/sourcegit
	doins -r "${S}"/opt/sourcegit/*
	fperms 755 /opt/sourcegit/sourcegit
	domenu "${FILESDIR}"/sourcegit.desktop
	doicon -s 256 "${S}"/usr/share/icons/sourcegit.png
}
