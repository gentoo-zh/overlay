# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake optfeature

DESCRIPTION="Lightweight NAS monitor (C++/Boost.Cobalt), a netdata replacement"
HOMEPAGE="https://github.com/microcai/nasmon.cpp"
SRC_URI="https://github.com/microcai/nasmon.cpp/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/nasmon.cpp-${PV}"

LICENSE="Boost-1.0 MIT"
SLOT="0"
KEYWORDS="~amd64"

# cobalt/asio are built from the vendored Boost tree; only liburing links
# against a system library.
DEPEND="sys-libs/liburing:="
RDEPEND="${DEPEND}"
BDEPEND=">=dev-build/cmake-3.20"

# The upstream tarball vendors the full Boost 1.92 source tree under
# third_party/boost_1_92_0 (~700 MB unpacked) and builds only cobalt + asio
# (plus their dependency closure) from it, with io_uring macros enabled;
# the system libboost_cobalt is prebuilt without BOOST_ASIO_HAS_IO_URING and
# would hang on the first async op, so the vendored copy is kept as-is.

src_prepare() {
	default

	# cmake_src_prepare scans every CMakeLists.txt below S for
	# cmake_minimum_required < 3.5 and QA-warns on them. The vendored Boost
	# tree contains such declarations in libraries we never build
	# (hana examples, test snippets, compute, iostreams tests); the ones we
	# do build are all >= 3.8. Skip the false-positive scan; the policy floor
	# is passed explicitly in src_configure for the real CMake 4 issue.
	CMAKE_QA_COMPAT_SKIP=1

	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DBOOST_ENABLE_PYTHON=OFF
		-DBOOST_SKIP_BUILD_TEST=ON
		# Vendored Boost sub-libraries (callable_traits, test/build) declare
		# cmake_minimum_required(VERSION 3.0/2.8.11); CMake >= 4 would error
		# without a policy floor. cmake.eclass adds -DCMAKE_POLICY_VERSION_MINIMUM=3.5
		# itself when it flags files < 3.5, but that scan also false-positives
		# on unused bundled libs (see src_prepare), so set the floor explicitly.
		-DCMAKE_POLICY_VERSION_MINIMUM=3.5
		# cmake.eclass sets BUILD_SHARED_LIBS=ON by default; that makes the
		# vendored boost build shared cobalt/context/date_time/container,
		# which collide with the system dev-libs/boost .so at install time
		# (cmake install skips files identical to the installed ones) and
		# leave nasmon linked against the system libboost_cobalt.so, which
		# lacks BOOST_ASIO_HAS_IO_URING. Keep everything static.
		-DBUILD_SHARED_LIBS=OFF
	)
	cmake_src_configure
}

src_install() {
	# cmake install already places bin/nasmon, the www dashboard and
	# lib/systemd/system/nasmon.service (GNUInstallDirs layout)
	cmake_src_install

	dodoc README.md
	newdoc third_party/boost_1_92_0/LICENSE_1_0.txt LICENSE-Boost-1.0
}

pkg_postinst() {
	optfeature "disk temperature via smartctl" sys-apps/smartmontools
	optfeature "ZFS pool stats via zpool" sys-fs/zfs

	elog "nasmon runs as root (zpool/smartctl need block-device access) and"
	elog "writes its data under /var/cache/nasmon."
	elog ""
	elog "Enable the service with: systemctl enable --now nasmon"
	elog ""
	elog "The dashboard is served by nasmon itself on a unix socket"
	elog "(/run/nasmon.sock); put nginx (or another reverse proxy) in front,"
	elog "see the upstream repository's nginx/nasmon.conf for an example."
	elog ""
	elog "Disk temperature via smartctl and ZFS pool stats via zpool are"
	elog "optional runtime features: install sys-apps/smartmontools and/or"
	elog "sys-fs/zfs to enable them."
}
