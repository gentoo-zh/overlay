# Copyright 1999-2023 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop pax-utils xdg

DESCRIPTION="A complete, free Microsoft Office-compatible alternative office suite"
HOMEPAGE="https://www.freeoffice.com/de/"
BASE_URI="https://www.softmaker.net/down/softmaker-freeoffice-2024-${PV}"
SRC_URI="${BASE_URI}-amd64.tgz"

S="${WORKDIR}"

LICENSE="SoftMaker"
SLOT="0"
KEYWORDS="~amd64"
LANGUAGES="ar bg da de el en-GB en-US es et fi fr hu id it ja kk ko lt lv nl pl pt pt-BR ro ru sl sv tr uk zh"
for lang in ${LANGUAGES}; do
	IUSE+="l10n_${lang%:*} "
done

RESTRICT="mirror strip bindist"

BDEPEND="
	app-admin/chrpath
	app-arch/xz-utils"
RDEPEND="
	dev-libs/glib:2
	dev-util/desktop-file-utils
	dev-util/gtk-update-icon-cache
	media-libs/gst-plugins-base:1.0
	media-libs/gstreamer:1.0
	media-libs/libglvnd
	media-libs/mesa
	net-misc/curl
	virtual/zlib
	x11-libs/libX11
	x11-libs/libXext
	x11-libs/libXmu
	x11-libs/libXrandr
	x11-libs/libXrender
	x11-misc/xdg-utils"

QA_PRESTRIPPED="*"
QA_PREBUILT="*"
QA_FLAGS_IGNORED="*"

font_clean(){
	for lang in ${LANGUAGES}; do
		use l10n_${lang%:*} && continue
		declare suf
		case ${lang%:*} in
			zh)
				suf="sc";;
			ko)
				suf="kr";;
			ja)
				suf="jp";;
		esac
		[[ ${suf} ]] || continue
		rm -f fonts/NotoSansCJK${suf}-Regular.otf
	done
}

free_clean(){
	for lang in ${LANGUAGES}; do
		use l10n_${lang%:*} && continue
		declare fix
		case ${lang%:*} in
			de)
				fix="de";;
		esac
		[[ ${fix} ]] || continue
		rm -f *free_${fix}.pdf
	done
}

lang_clean(){
for lang in ${LANGUAGES}; do
		use l10n_${lang%:*} && continue
		declare suffix
		case ${lang%:*} in
			da)
				suffix="dk";;
			el)
				suffix="gr";;
			en-US)
				suffix="us";;
			en-GB)
				suffix="uk";;
			et)
				suffix="ee";;
			ja)
				suffix="jp";;
			kk)
				suffix="kz";;
			ko)
				suffix="kr";;
			pt-BR)
				suffix="pb";;
			sl)
				suffix="si";;
			sv)
				suffix="se";;
			uk)
				suffix="ua";;
			*)
				suffix="${lang%:*}";;
		esac
		rm *_${suffix}.dwr
	done

}

doc_clean(){
for lang in ${LANGUAGES}; do
		use l10n_${lang%:*} && continue
		declare doc
		case ${lang%:*} in
			da)
				doc="dk";;
			el)
				doc="gr";;
			en-US)
				doc="us";;
			en-GB)
				doc="uk";;
			et)
				doc="ee";;
			ja)
				doc="jp";;
			kk)
				doc="kz";;
			ko)
				doc="kr";;
			pt-BR)
				doc="pb";;
			sl)
				doc="si";;
			sv)
				doc="se";;
			uk)
				doc="ua";;
			*)
				doc="${lang%:*}";;
		esac
		rm inst/*_${doc}.zip
	done

}

src_unpack() {
	:
}

src_install(){
	mkdir -p "${ED}/usr/lib64/${PN}"
	cd "${ED}/usr/lib64/${PN}"

	unpack ${A}
	xz -d "freeoffice2024.tar.lzma" || die
	tar x --no-same-owner -f "freeoffice2024.tar" \
		&& rm "freeoffice2024.tar" || die
	rm "installfreeoffice"
	# 1238 bundles libdecor and its plugins, which no program in the package loads
	rm libdecor-{cairo,gtk,main}.so || die

	chrpath --delete "textmaker"
	chrpath --delete "planmaker"
	chrpath --delete "presentations"

	font_clean
	lang_clean
	free_clean
	doc_clean

	for m in "${FILESDIR}"/*.desktop; do
		domenu "${m}"
	done

	for size in 16 24 32 48 64 128 256 512; do
		newicon -s ${size} icons/pml_${size}.png ${PN}-planmaker.png
		newicon -s ${size} icons/prl_${size}.png ${PN}-presentations.png
		newicon -s ${size} icons/tml_${size}.png ${PN}-textmaker.png
	done

	insinto /usr/share/mime/packages
	doins mime/softmaker-freeoffice24.xml

	pax-mark -m "${ED}"/usr/lib64/${PN}/planmaker
	pax-mark -m "${ED}"/usr/lib64/${PN}/presentations
	pax-mark -m "${ED}"/usr/lib64/${PN}/textmaker
}

pkg_postinst(){
	einfo
	elog "In order to use Softmaker Freeoffice, you need a serial number."
	elog "To obtain a valid free serial number, please visit"
	elog "https://www.freeoffice.com/en/download"
	einfo
	xdg_pkg_postinst
}
