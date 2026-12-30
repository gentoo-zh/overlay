# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit optfeature

DESCRIPTION="Fill your console with Hollywood melodrama technobabble"
HOMEPAGE="https://github.com/dustinkirkland/hollywood"
SRC_URI="https://github.com/dustinkirkland/hollywood/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	app-misc/tmux
"

src_prepare() {
	default
	# Gentoo installs bat as bat, not Debian's batcat
	sed -i 's/batcat/bat/g' lib/hollywood/bat || die
	# Gentoo man pages are not always gzipped
	sed -i 's/\\.1\\.gz/\\.1/' lib/hollywood/man || die
}

src_install() {
	dobin bin/hollywood bin/wallstreet
	exeinto /usr/lib/hollywood
	doexe lib/hollywood/*
	exeinto /usr/lib/wallstreet
	doexe lib/wallstreet/*
	insinto /usr/share
	doins -r share/hollywood share/wallstreet
	doman share/man/man1/*.1
}

pkg_postinst() {
	optfeature_header "Install these packages for more widgets:"
	optfeature "apg, errno, hexdump, logs, man, sshart and stat widgets" app-admin/ccze
	optfeature "apg widget" app-admin/apg
	optfeature "atop widget" sys-process/atop
	optfeature "bat widget" sys-apps/bat
	optfeature "bmon widget" net-analyzer/bmon
	optfeature "cmatrix widget" app-misc/cmatrix
	optfeature "code widget" dev-python/pygments
	optfeature "errno widget" sys-apps/moreutils
	optfeature "figlet widget" app-misc/figlet
	optfeature "htop widget" sys-process/htop
	optfeature "jp2a and map widgets" media-gfx/jp2a
	optfeature "mplayer widget" media-video/mplayer
	optfeature "pv widget" sys-apps/pv
	optfeature "tree widget" app-text/tree
	optfeature "byobu as the session launcher" app-misc/byobu
	optfeature "wallstreet img2txt widget" media-libs/libcaca
	optfeature "wallstreet newsboat widget" net-news/newsboat
	optfeature "wallstreet rsstail and ticker widgets" net-news/rsstail
	optfeature "wallstreet ticker and w3m widgets" www-client/w3m
}
