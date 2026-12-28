# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Build natively compiled apps for mobile, web, and desktop from a single codebase"
HOMEPAGE="https://flutter.dev/"
SRC_URI="
	https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${PV}-stable.tar.xz
"

S="${WORKDIR}/${PN%-bin}"

LICENSE="BSD Apache-2.0 CC-BY-4.0"
SLOT="0"
KEYWORDS="-* ~amd64"

IUSE="doc examples source system-dart"

# dev-lang/dart version follow:
# https://docs.flutter.dev/install/archive#stable-channel
RDEPEND="
	acct-group/flutter
	app-accessibility/at-spi2-core:2
	app-arch/unzip
	dev-libs/glib:2
	dev-libs/wayland
	dev-vcs/git
	media-libs/fontconfig
	media-libs/libepoxy
	x11-libs/cairo
	x11-libs/gtk+:3
	x11-libs/pango
	system-dart? ( ~dev-lang/dart-3.14.4 )
"
BDEPEND="acct-group/flutter"
IDEPEND="sys-apps/acl"

DOCS=( CHANGELOG.md CONTRIBUTING.md README.md )
PATCHES=(
	"${FILESDIR}/flutter-bin-3.50.3-no-live-update.patch"
)

QA_PREBUILT="opt/flutter/*"

src_prepare() {
	default

	rm bin/*.bat || die

	if use system-dart; then
		sed --in-place --regexp-extended '/DART_SDK_PATH=/s:".+":"/usr/lib/dart":' bin/internal/shared.sh || die
		rm -r bin/cache/dart-sdk || die
	fi
}

src_install() {
	local mydirs=( bin packages pubspec.lock pubspec.yaml )
	use doc && mydirs+=( docs )
	use examples && mydirs+=( examples )
	use source && mydirs+=( dev engine )

	dodir /opt/flutter
	cp -art "${ED}/opt/flutter" "${mydirs[@]}" || die

	local dirs=(
		"${ED}/opt/flutter/bin/cache"/{artifacts,downloads}
		"${ED}/opt/flutter/packages/flutter_tools/.dart_tool"
	)
	chown -R root:flutter "${dirs[@]}" || die
	keepdir /opt/flutter/bin/cache/downloads
	find "${dirs[@]}" -type d -exec chmod g+ws {} + || die
	find "${dirs[@]}" -type f -not -name ".keep_${CATEGORY}_${PN}-*" -exec chmod g+w {} + || die

	touch "${ED}/opt/flutter/bin/cache/lockfile" "${ED}/opt/flutter/bin/cache/flutter_version_check.stamp"
	local files=(
		"${ED}/opt/flutter/bin/cache/lockfile"
		"${ED}/opt/flutter/bin/cache"/*.stamp
	)
	fowners root:flutter "${files[@]#"${ED}"}"
	fperms 0660 "${files[@]#"${ED}"}"

	if use system-dart; then
		dosym -r /usr/lib/dart /opt/flutter/bin/cache/dart-sdk
	fi

	newenvd - "70flutter" <<- EOF
		PATH="${EPREFIX}/opt/flutter/bin"
		ROOTPATH="${EPREFIX}/opt/flutter/bin"
	EOF
}

pkg_postinst() {
	setfacl --modify=default:group::rwx /opt/flutter/bin/cache/{artifacts,downloads}
	elog "If you want to use flutter, please join the flutter group first"
	elog "to obtain write permissions for the Flutter cache (/opt/flutter/bin/cache)."
	elog "You can use the following command to add a user to the flutter group:"
	elog "  gpasswd -a <USER> flutter"
}

pkg_postrm() {
	if [[ -z "${REPLACED_BY_VERSION}" ]]; then
		ewarn "The ${EPREFIX}/opt/flutter directory may contain leftover files"
		ewarn "(e.g. cached artifacts). If you no longer need Flutter, you may"
		ewarn "remove it manually:"
		ewarn "	rm -rf ${EPREFIX}/opt/flutter"
	fi
}
