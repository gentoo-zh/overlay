# Copyright 2025-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.89.0"

inherit cargo systemd shell-completion

DESCRIPTION="A distinctive utility file server"
HOMEPAGE="https://github.com/sigoden/dufs"
SRC_URI="
	https://github.com/sigoden/dufs/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/gentoo-zh-drafts/dufs/releases/download/v${PV}/${P}-crates.tar.xz
"

LICENSE="|| ( Apache-2.0 MIT )"
# Dependent crate licenses
LICENSE+=" Apache-2.0 BSD CDLA-Permissive-2.0 ISC MIT Unicode-3.0 ZLIB"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~riscv"

IUSE="+tls"

RDEPEND="
	acct-group/${PN}
	acct-user/${PN}
"

src_configure() {
	local myfeatures=(
		$(usev tls)
	)

	cargo_src_configure --no-default-features
}

src_compile() {
	cargo_src_compile

	mkdir completions
	"$(cargo_target_dir)/${PN}" --completions bash > "completions/${PN}" || die
	"$(cargo_target_dir)/${PN}" --completions fish > "completions/${PN}.fish" || die
	"$(cargo_target_dir)/${PN}" --completions zsh > "completions/_${PN}" || die
}

src_install() {
	cargo_src_install

	insinto "/etc/${PN}"
	newins "${FILESDIR}/${PN}-config.yaml" "config.yaml.example"

	newinitd "${FILESDIR}/${PN}.initd" "${PN}"

	systemd_dounit "${FILESDIR}/${PN}.service"
	systemd_newunit "${FILESDIR}/${PN}_at.service" "${PN}@.service"

	dobashcomp "completions/${PN}"
	dofishcomp "completions/${PN}.fish"
	dozshcomp "completions/_${PN}"
}

pkg_postinst() {
	local v
	for v in ${REPLACING_VERSIONS}; do
		if ver_test "${v}" -lt 0.48.0; then
			ewarn "allow-symlink was renamed to external-symlinks. dufs refuses to start"
			ewarn "with the old key, so update your files in ${EROOT}/etc/${PN}."
		fi
		if ver_test "${v}" -lt 0.49.0; then
			ewarn "tokengen-secret moved under the set: key, and the --tokengen-secret"
			ewarn "option and DUFS_TOKENGEN_SECRET variable were removed. dufs refuses"
			ewarn "to start with the old key, so update your files in ${EROOT}/etc/${PN}."
		fi
	done
}
