# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

DESCRIPTION="An open-source AI agent that lives in your terminal"
HOMEPAGE="https://github.com/QwenLM/qwen-code"
SRC_URI="
	https://registry.npmjs.org/@qwen-code/${PN}/-/${P}.tgz
	amd64? (
		https://registry.npmjs.org/@qwen-code/native-linux-x64/-/native-linux-x64-${PV}.tgz
			-> ${P}-native-linux-x64.tgz
	)
	arm64? (
		https://registry.npmjs.org/@qwen-code/native-linux-arm64/-/native-linux-arm64-${PV}.tgz
			-> ${P}-native-linux-arm64.tgz
	)
"
S="${WORKDIR}/package"

LICENSE="Apache-2.0 BSD ISC MIT || ( Apache-2.0 MPL-2.0 ) || ( MIT Unlicense )"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
QA_PREBUILT="
	usr/lib*/node_modules/@qwen-code/${PN}/vendor/ripgrep/*-linux/rg
	usr/lib*/node_modules/@qwen-code/${PN}/vendor/landlock-run/*-linux/qwen-landlock-run
	usr/lib*/node_modules/@qwen-code/${PN}/vendor/session-scan/*-linux/qwen-session-scan
	usr/lib*/node_modules/@qwen-code/${PN}/opentui-assets/@opentui/core-linux-*/libopentui.so
"

RDEPEND="
	>=net-libs/nodejs-22
	sys-libs/glibc
"

src_unpack() {
	unpack ${P}.tgz

	# The native tools moved to a per-platform package; the CLI falls back
	# to vendor/ in its own directory when that package is absent.
	local arch=x64
	use arm64 && arch=arm64
	tar -xzf "${DISTDIR}/${P}-native-linux-${arch}.tgz" -C "${S}" \
		--strip-components=1 package/vendor || die
}

src_prepare() {
	default

	local other=arm64
	use arm64 && other=x64
	rm -r opentui-assets/@opentui/core-{darwin-*,linux-${other}} || die
}

src_install() {
	local dir=/usr/$(get_libdir)/node_modules/@qwen-code/${PN}
	local arch=x64
	use arm64 && arch=arm64

	insinto "${dir}"
	doins -r .
	fperms +x "${dir}"/{cli-entry.js,vendor/{ripgrep/${arch}-linux/rg,landlock-run/${arch}-linux/qwen-landlock-run,session-scan/${arch}-linux/qwen-session-scan}}
	dosym -r "${dir}/cli-entry.js" /usr/bin/qwen
}
