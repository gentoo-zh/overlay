# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=uv-build
PYTHON_COMPAT=( python3_{12..15} )
PYPI_VERIFY_REPO="https://github.com/termux/termux-language-server"
inherit distutils-r1 pypi

DESCRIPTION="A language server for some specific Bash scripts"
HOMEPAGE="
	https://github.com/termux/termux-language-server
	https://pypi.org/project/termux-language-server
"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

RDEPEND="
	>=dev-libs/tree-sitter-bash-0.25.1[python,${PYTHON_USEDEP}]
	>=dev-python/fqdn-1.5.1[${PYTHON_USEDEP}]
	>=dev-python/lsp-tree-sitter-0.2.18[${PYTHON_USEDEP}]
	>=dev-python/rfc3987-1.3.8[${PYTHON_USEDEP}]
	dev-python/platformdirs[${PYTHON_USEDEP}]
	dev-python/jinja2[${PYTHON_USEDEP}]
"
