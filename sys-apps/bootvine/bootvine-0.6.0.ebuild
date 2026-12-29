# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.95.0"

inherit cargo systemd

DESCRIPTION="Boot and shutdown progress for systemd or OpenRC, as a dependency tree"
HOMEPAGE="https://codeberg.org/wvhulle/bootvine"
SRC_URI="
	https://codeberg.org/wvhulle/bootvine/archive/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/gentoo-zh-drafts/bootvine/releases/download/v${PV}/${P}-crates.tar.xz
"

# Build in the bootvine workspace member so the scripted-demos member is not built.
S="${WORKDIR}/${PN}/bootvine"

LICENSE="GPL-3+"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 BSD CC0-1.0 ISC MIT Unicode-3.0 Unicode-DFS-2016 WTFPL-2 ZLIB
"
SLOT="0"
KEYWORDS="~amd64"

# The binary is built for exactly one init system; both features together do
# not compile. OpenRC is the choice without the systemd flag.
IUSE="systemd"

# rustc takes LDFLAGS via cargo.eclass's RUSTFLAGS but not the full CFLAGS set,
# so the binary would otherwise trip portage's "Files built without respecting
# CFLAGS" install notice.
QA_FLAGS_IGNORED="usr/bin/bootvine"

src_configure() {
	local myfeatures=( $(usex systemd systemd openrc) )

	# Upstream defaults to the systemd feature; drop it so the feature list
	# above alone decides the wiring.
	cargo_src_configure --no-default-features
}

src_install() {
	cargo_src_install

	local systemd_files="${WORKDIR}/${PN}/bootvine-systemd/system-files"
	local openrc_files="${WORKDIR}/${PN}/bootvine-openrc/system-files"

	if use systemd; then
		systemd_dounit "${systemd_files}"/systemd/bootvine.service
		systemd_dounit "${systemd_files}"/systemd/bootvine-shutdown.service
		insinto /usr/lib/systemd/system/systemd-hibernate-resume.service.d
		doins "${systemd_files}"/systemd/systemd-hibernate-resume.service.d/bootvine.conf

		# Dracut module for the initrd-stage display; it pulls the systemd
		# units into the initramfs, so it is meaningless without the feature.
		exeinto /usr/lib/dracut/modules.d/90bootvine
		doexe "${systemd_files}"/dracut/90bootvine/module-setup.sh
	else
		doinitd "${openrc_files}"/openrc/bootvine
	fi
}

src_test() {
	# The '--' keeps cargo_src_test's splitter from treating '-p' as a skip filter.
	# The systemd feature belongs to bootvine, so every tested member must be
	# selected in one invocation for the feature to resolve.
	if use systemd; then
		cargo_src_test -p bootvine -p bootvine-screen -p bootvine-service-manager -p bootvine-openrc -p bootvine-systemd --
	else
		cargo_src_test -p bootvine -p bootvine-screen -p bootvine-service-manager -p bootvine-openrc --
	fi
}
