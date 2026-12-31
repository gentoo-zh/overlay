# Copyright 2025 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit unpacker systemd

DESCRIPTION="An advanced Web Panel • Built for SagerNet/Sing-Box"
HOMEPAGE="https://github.com/alireza0/s-ui"
SRC_URI="
	amd64? ( https://github.com/alireza0/s-ui/releases/download/v${PV}/s-ui-linux-amd64.tar.gz -> ${P}-amd64.tar.gz )
	arm64? ( https://github.com/alireza0/s-ui/releases/download/v${PV}/s-ui-linux-arm64.tar.gz -> ${P}-arm64.tar.gz )
"
S="${WORKDIR}"
LICENSE="GPL-3"

SLOT="0"
KEYWORDS="~amd64 ~arm64"

RESTRICT="strip"

src_prepare() {
	sed -i 's|ExecStart=.*|ExecStart=/usr/bin/sui|' "${S}/s-ui/s-ui.service" || die
	sed -i 's|WorkingDirectory=.*|WorkingDirectory=/var/lib/s-ui|' "${S}/s-ui/s-ui.service" || die
	sed -i '/^WorkingDirectory=/aEnvironment=SUI_DB_FOLDER=/var/lib/s-ui' "${S}/s-ui/s-ui.service" || die
	# without a database it starts with the login admin/admin on all addresses
	sed -i '/^\[Unit\]/aConditionPathExists=/var/lib/s-ui/s-ui.db' "${S}/s-ui/s-ui.service" || die

	default
}

src_install() {
	dobin "${S}/s-ui/sui"
	newinitd "${FILESDIR}/s-ui.initd" s-ui
	systemd_dounit "${S}/s-ui/s-ui.service"
	keepdir /var/lib/s-ui
}

pkg_postinst() {
	elog "Set the admin password before starting the service for the first time:"
	elog "  SUI_DB_FOLDER=/var/lib/s-ui sui admin -reset"
	elog "Older installations may still have the default login admin/admin."
	elog "The same command changes it."
}
