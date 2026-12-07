# Copyright 2021-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15}  )
DISTUTILS_USE_PEP517=setuptools
inherit distutils-r1 pypi

DESCRIPTION="Detect OS dark mode from Python"
HOMEPAGE="https://github.com/albertosottile/darkdetect"

LICENSE="BSD"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~x86"

src_prepare() {
	distutils-r1_src_prepare

	# The license table and classifier trigger setuptools deprecation warnings
	sed -i -e '/License :: /d' \
		-e '/^\[project\.license\]$/,/^text = /c\license = "BSD-3-Clause"' \
		pyproject.toml || die
}
