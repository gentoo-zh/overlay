# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Fill your console with Hollywood melodrama technobabble"
HOMEPAGE="https://github.com/dustinkirkland/hollywood"
SRC_URI="https://github.com/dustinkirkland/hollywood/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-misc/tmux
"

src_install() {
	insinto /usr
	dobin bin/hollywood
	dodir lib/hollywood
	exeinto /usr/lib/hollywood
	doexe lib/hollywood/*
	doins -r share
}
