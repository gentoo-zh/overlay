# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..15} )

inherit distutils-r1 pypi

DESCRIPTION="Fluent Design widgets for PySide6"
HOMEPAGE="https://qfluentwidgets.com/ https://github.com/zhiyiYo/PyQt-Fluent-Widgets"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

RDEPEND="
	dev-python/darkdetect[${PYTHON_USEDEP}]
	dev-python/pyside[gui,multimedia,svg,widgets,xml,${PYTHON_USEDEP}]
	>=dev-python/pysidesix-frameless-window-0.8.0[${PYTHON_USEDEP}]
"

src_prepare() {
	# 删除 setup.py 中包含 License :: 的分类器行
	sed -i '/License ::/d' setup.py || die

	distutils-r1_src_prepare
}
