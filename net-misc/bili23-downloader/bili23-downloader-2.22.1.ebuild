# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )

inherit desktop python-single-r1 xdg-utils

DESCRIPTION="Cross-platform Bilibili video downloader"
HOMEPAGE="https://bili23.scott-sloan.cn/ https://github.com/ScottSloan/Bili23-Downloader"
SRC_URI="https://github.com/ScottSloan/Bili23-Downloader/archive/refs/tags/v${PV}.tar.gz -> ${P}.gh.tar.gz"
S="${WORKDIR}/Bili23-Downloader-${PV}"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"

PATCHES=(
	"${FILESDIR}/${P}-no-auto-update-toast.patch"
)

RDEPEND="
	${PYTHON_DEPS}

	$(python_gen_cond_dep '
		dev-python/darkdetect[${PYTHON_USEDEP}]
		dev-python/httpx[${PYTHON_USEDEP}]
		dev-python/jeepney[${PYTHON_USEDEP}]
		dev-python/orjson[${PYTHON_USEDEP}]
		dev-python/protobuf[${PYTHON_USEDEP}]
		dev-python/psutil[${PYTHON_USEDEP}]
		dev-python/pyside[gui,multimedia,network,svg,widgets,xml,${PYTHON_USEDEP}]
		dev-python/pyside6-fluent-widgets[${PYTHON_USEDEP}]
		dev-python/qrcode[${PYTHON_USEDEP}]
	')
	media-video/ffmpeg
"

src_install() {
	# 上游没有 setup.py 与控制台入口点：程序以顶层包形式从源码目录导入
	# （gui 还是无 __init__.py 的命名空间包），distutils 装不出能运行的东西
	insinto /opt/${PN}
	doins -r src/*

	cat > "${T}/${PN}" <<-EOF || die
	#!/usr/bin/python
	import sys

	sys.path.insert(0, "${EPREFIX}/opt/${PN}")

	import main

	main._main()
	EOF
	python_doscript "${T}/${PN}"

	newicon -s scalable assets/app.svg ${PN}.svg

	domenu "${FILESDIR}/${PN}.desktop"

	sed -e "s|__VERSION__|${PV}|g" \
		-e "s|__DATE__|$(date -u +%F)|g" \
		assets/com.scottsloan.bili23.metainfo.xml > "${T}/com.scottsloan.bili23.metainfo.xml" || die
	insinto /usr/share/metainfo
	doins "${T}/com.scottsloan.bili23.metainfo.xml"

	dodoc LICENSE
}

pkg_postrm() {
	xdg_pkg_postrm
}

pkg_postinst() {
	xdg_icon_cache_update
}
