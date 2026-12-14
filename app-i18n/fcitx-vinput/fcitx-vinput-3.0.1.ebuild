# Copyright 2025-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake udev xdg

# Upstream renamed the project to vinput in 3.0 (the source tarball, project
# name and install paths follow); the package stays fcitx-vinput to match the
# other fcitx addons.
MY_PN="vinput"
MY_P="${MY_PN}-${PV}"

# Prebuilt sherpa-onnx runtime shared libraries bundled by upstream. The
# project links against these and installs them privately under
# /usr/lib*/vinput. Keep in sync with scripts/sherpa-onnx-vars.sh.
SHERPA_PV=2.0.3

DESCRIPTION="Voice input addon for Fcitx5 with local sherpa-onnx ASR and LLM postprocess"
HOMEPAGE="https://github.com/vinput-universe/vinput"
SRC_URI="
	https://github.com/vinput-universe/${MY_PN}/releases/download/v${PV}/${MY_P}.tar.gz
	https://github.com/k2-fsa/sherpa-onnx/releases/download/v${SHERPA_PV}/sherpa-onnx-v${SHERPA_PV}-linux-x64-shared-no-tts.tar.bz2
	arm64? (
		https://github.com/k2-fsa/sherpa-onnx/releases/download/v${SHERPA_PV}/sherpa-onnx-v${SHERPA_PV}-linux-aarch64-shared-cpu.tar.bz2
	)
"
S="${WORKDIR}/${MY_P}"

# vinput: GPL-3; bundled sherpa-onnx: Apache-2.0; bundled onnxruntime
# and the silero VAD model (data/vad/silero_vad.onnx): MIT.
# Header-only libraries vendored in 3rdparty/: CLI11 (BSD), readerwriterqueue
# (BSD-2, ZLIB), scope-lite (Boost-1.0), tl-expected (CC0-1.0), the rest MIT.
LICENSE="GPL-3 Apache-2.0 BSD BSD-2 Boost-1.0 CC0-1.0 MIT ZLIB"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="systemd test"

# Bundled prebuilt sherpa-onnx/onnxruntime shared libraries.
QA_PREBUILT="usr/lib*/vinput/*"
RESTRICT="strip !test? ( test )"

# The daemon needs sd-bus. Build it against libsystemd on systemd systems
# and elogind's libelogind everywhere else, so the addon stays installable
# on OpenRC profiles too.
COMMON_DEPEND="
	app-arch/libarchive:=
	app-i18n/fcitx:5
	dev-qt/qtbase:6[gui,network,widgets]
	media-libs/libpulse
	net-misc/curl
	systemd? ( sys-apps/systemd:= )
	!systemd? ( sys-auth/elogind )
"
RDEPEND="${COMMON_DEPEND}"
DEPEND="${COMMON_DEPEND}"
BDEPEND="
	dev-qt/qttools:6[linguist]
	sys-devel/gettext
	virtual/pkgconfig
"

PATCHES=(
	"${FILESDIR}"/${PN}-3.0.1-sdbus-provider.patch
)

src_prepare() {
	cmake_src_prepare

	# The aarch64 sherpa-onnx build ships no headers. Like upstream's
	# scripts/build-sherpa-onnx.sh, take them from the x64 build.
	if use arm64; then
		mv "${WORKDIR}"/sherpa-onnx-v${SHERPA_PV}-linux-x64-shared-no-tts/include \
			"${WORKDIR}"/sherpa-onnx-v${SHERPA_PV}-linux-aarch64-shared-cpu/ || die
	fi
}

src_configure() {
	# Upstream picks a different sherpa-onnx build per arch, see
	# scripts/sherpa-onnx-vars.sh.
	local sherpa_dir="${WORKDIR}/sherpa-onnx-v${SHERPA_PV}-linux-"
	if use arm64; then
		sherpa_dir+="aarch64-shared-cpu"
	else
		sherpa_dir+="x64-shared-no-tts"
	fi

	# Without a systemd profile, build sd-bus against libelogind instead.
	local sdbus_provider=libelogind
	use systemd && sdbus_provider=libsystemd

	local mycmakeargs=(
		-DVINPUT_PROJECT_VERSION="${PV}"
		-DVINPUT_PACKAGE_RELEASE="1"
		-DVINPUT_PACKAGE_HOMEPAGE_URL="${HOMEPAGE}"
		-DVINPUT_RUNTIME_MODE="bundled"
		-DVINPUT_QT_MAJOR=6
		-DVINPUT_SDBUS_PROVIDER="${sdbus_provider}"
		-DUDEV_RULES_DIR="${EPREFIX}$(get_udevdir)/rules.d"
		-DBUILD_TESTING=$(usex test)
		# Upstream turns on LTO for RelWithDebInfo builds.
		-DCMAKE_INTERPROCEDURAL_OPTIMIZATION=OFF
		-DCMAKE_PREFIX_PATH="${sherpa_dir}"
	)

	cmake_src_configure
}

pkg_postinst() {
	xdg_pkg_postinst
	udev_reload
}

pkg_postrm() {
	xdg_pkg_postrm
	udev_reload
}
