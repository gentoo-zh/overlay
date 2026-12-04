# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit optfeature

DESCRIPTION="Command-line client for Proton Drive"
HOMEPAGE="
	https://proton.me/drive
	https://github.com/ProtonDriveApps/sdk/tree/main/cli
"
SRC_URI="
	amd64? (
		elibc_glibc? (
			https://proton.me/download/drive/cli/${PV}/linux-x64/proton-drive
				-> ${P}-amd64
		)
		elibc_musl? (
			https://proton.me/download/drive/cli/${PV}/linux-x64-musl/proton-drive
				-> ${P}-amd64-musl
		)
	)
	arm64? (
		elibc_glibc? (
			https://proton.me/download/drive/cli/${PV}/linux-arm64/proton-drive
				-> ${P}-arm64
		)
		elibc_musl? (
			https://proton.me/download/drive/cli/${PV}/linux-arm64-musl/proton-drive
				-> ${P}-arm64-musl
		)
	)
"
S="${WORKDIR}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
IUSE="cpu_flags_x86_avx cpu_flags_x86_avx2"
REQUIRED_USE="amd64? ( cpu_flags_x86_avx cpu_flags_x86_avx2 )"
RESTRICT="strip"

RDEPEND="
	app-crypt/libsecret
	elibc_glibc? ( >=sys-libs/glibc-2.17 )
"

QA_PREBUILT="usr/bin/proton-drive"

src_unpack() {
	cp "${DISTDIR}/${A}" proton-drive || die
	chmod +x proton-drive || die
}

src_install() {
	dobin proton-drive
}

pkg_postinst() {
	optfeature "opening the sign-in page in a browser" x11-misc/xdg-utils
	optfeature "storing the session in pass (PROTON_DRIVE_CREDENTIALS_STORE=pass)" app-admin/pass
}
