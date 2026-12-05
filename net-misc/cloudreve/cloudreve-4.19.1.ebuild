# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit shell-completion check-reqs go-module systemd tmpfiles

COMMIT="19da0fe1ecd40971fafa813983d769fdce41573c"

DESCRIPTION="Self-hosted file management system with multi-cloud support"
HOMEPAGE="https://cloudreve.org"
SRC_URI="
	https://github.com/cloudreve/cloudreve/archive/refs/tags/${PV}.tar.gz
		-> ${P}.tar.gz
	https://github.com/cloudreve/frontend/archive/${COMMIT}.tar.gz
		-> ${PN}-frontend-${COMMIT}.tar.gz
	https://github.com/gentoo-zh-drafts/cloudreve/releases/download/${PV}/${P}-vendor.tar.xz
	https://github.com/gentoo-zh-drafts/cloudreve/releases/download/${PV}/frontend-offline-mirror-${COMMIT}.tar.xz
"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"

DEPEND="
	acct-user/cloudreve
	acct-group/cloudreve
"
RDEPEND="${DEPEND}"
BDEPEND="
	acct-user/cloudreve
	app-arch/zip
	>=dev-lang/go-1.26.5
	>=net-libs/nodejs-20.17.0
	sys-apps/yarn
"

CHECKREQS_DISK_BUILD="9G"

PATCHES=(
	"${FILESDIR}/${P}-fix-unixsocket-perm.patch"
)

pkg_setup() {
	check-reqs_pkg_setup
}

src_unpack() {
	default

	cd "${S}" || die
	rmdir assets || die
	mv "${WORKDIR}/frontend-${COMMIT}" assets || die
	ln -s "${WORKDIR}/offline-mirror" \
		"${S}/assets/offline-mirror" || die
}

src_prepare() {
	default

	rm "${S}/assets/package-lock.json" || die
	cat > "${S}/assets/.yarnrc" <<-EOF || die
		yarn-offline-mirror "./offline-mirror"
		yarn-offline-mirror-pruning false
	EOF
}

src_compile() {
	# Build frontend
	cd "${S}/assets" || die
	yarn install --offline --frozen-lockfile || die
	yarn version --new-version "${PV}" --no-git-tag-version || die
	yarn run build || die

	# Pack frontend
	cd ../ || die
	zip -r - assets/build > assets.zip || die
	mv assets.zip application/statics || die

	# Build backend
	ego build -o cloudreve -ldflags \
		"-X github.com/cloudreve/Cloudreve/v4/application/constants.BackendVersion=${PV}"

	./cloudreve completion bash > "${PN}.bash" || die
	./cloudreve completion zsh > "${PN}.zsh" || die
	./cloudreve completion fish > "${PN}.fish" || die
}

src_install() {
	dobin cloudreve

	newbashcomp "${PN}.bash" "${PN}"
	newzshcomp "${PN}.zsh" "_${PN}"
	dofishcomp "${PN}.fish"

	newinitd "${FILESDIR}/${PN}.initd" "${PN}"
	newconfd "${FILESDIR}/${PN}.confd" "${PN}"

	systemd_dounit "${FILESDIR}/${PN}.service"
	newtmpfiles - "${PN}.conf" <<-EOF || die
	d /run/cloudreve 0755 cloudreve cloudreve - -
	EOF

	diropts -m 0750 -o cloudreve -g cloudreve
	keepdir /var/log/cloudreve
	dodir /etc/cloudreve

	insinto /etc/cloudreve
	insopts -m 0640 -o cloudreve -g cloudreve
	doins "${FILESDIR}/conf.ini"
}

pkg_postinst() {
	tmpfiles_process "${PN}".conf
}
