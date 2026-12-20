# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
PYTHON_COMPAT=( python3_{12..15} )
inherit optfeature python-single-r1 xdg

DESCRIPTION="Integrates EVE-NG (aka UNetLab) with Linux desktop"
HOMEPAGE="https://github.com/SmartFinn/eve-ng-integration"
SRC_URI="https://github.com/SmartFinn/eve-ng-integration/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

REQUIRED_USE="${PYTHON_REQUIRED_USE}"

RDEPEND="
	${PYTHON_DEPS}
	net-misc/inetutils[telnet]
"
BDEPEND="${PYTHON_DEPS}"

src_install() {
	default
	python_fix_shebang "${ED}"/usr/bin/eve-ng-integration
}

pkg_postinst(){
	xdg_pkg_postinst
	optfeature "wireshark Support" net-analyzer/wireshark
	optfeature "x11-ssh-askpass Support" net-misc/x11-ssh-askpass
	optfeature "Docker Support" app-containers/docker
}
