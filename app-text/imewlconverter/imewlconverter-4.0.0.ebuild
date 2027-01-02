# Copyright 2024-2027 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.89.0"

CRATES="
	adler2@2.0.1
	aho-corasick@1.1.5
	android_system_properties@0.1.7
	anstream@1.0.1
	anstyle-parse@1.0.1
	anstyle-query@1.1.6
	anstyle-wincon@3.0.12
	anstyle@1.0.15
	assert_cmd@2.2.2
	atomic-waker@1.1.2
	aws-lc-rs@1.20.0
	aws-lc-sys@0.48.0
	base64@0.23.1
	bitflags@2.13.2
	bstr@1.14.0
	bumpalo@3.20.4
	bytes@1.12.2
	cc@1.15.0
	cfg-if@1.0.5
	cfg_aliases@0.2.2
	chacha20@0.10.2
	chardetng@0.1.17
	clap@4.6.10
	clap_builder@4.6.10
	clap_derive@4.6.9
	clap_lex@1.1.2
	cmake@0.1.58
	colorchoice@1.0.6
	console@0.16.8
	constant_time_eq@0.6.2
	core-foundation-sys@0.8.7
	core-foundation@0.10.1
	core_detect@1.0.0
	cpufeatures@0.3.2
	crc32c@0.6.9
	crc32fast@1.5.6
	difflib@0.4.0
	displaydoc@0.2.7
	dunce@1.0.5
	encode_unicode@1.0.0
	encoding_rs@0.8.44
	equivalent@1.0.3
	errno@0.3.15
	fastrand@2.5.0
	find-msvc-tools@0.1.18
	flate2@1.1.11
	form_urlencoded@1.2.3
	futures-channel@0.3.34
	futures-core@0.3.34
	futures-macro@0.3.34
	futures-sink@0.3.34
	futures-task@0.3.34
	futures-util@0.3.34
	getrandom@0.2.17
	getrandom@0.4.4
	hashbrown@0.17.2
	heck@0.5.0
	http-body-util@0.1.5
	http-body@1.1.0
	http@1.6.0
	httparse@1.10.1
	hyper-rustls@0.27.11
	hyper-util@0.1.22
	hyper@1.13.1
	icu_collections@2.4.0
	icu_locale_core@2.4.0
	icu_normalizer@2.4.0
	icu_normalizer_data@2.4.0
	icu_properties@2.4.0
	icu_properties_data@2.4.0
	icu_provider@2.4.0
	idna@1.1.0
	idna_adapter@1.2.2
	indexmap@2.15.0
	insta@1.49.0
	ipnet@2.12.3
	is_terminal_polyfill@1.70.2
	itoa@1.0.19
	jni-macros@0.22.5
	jni-sys-macros@0.4.1
	jni-sys@0.4.1
	jni@0.22.5
	jobserver@0.1.36
	js-sys@0.3.107
	libc@0.2.192
	linux-raw-sys@0.12.1
	litemap@0.8.3
	log@0.4.35
	lru-slab@0.1.3
	memchr@2.8.4
	miniz_oxide@0.9.1
	mio@1.2.6
	multiversion_no_op@1.0.0
	nix@0.32.0
	ntapi@0.4.3
	objc2-core-foundation@0.3.2
	objc2-io-kit@0.3.2
	once_cell@1.21.4
	once_cell_polyfill@1.70.2
	openssl-probe@0.2.2
	percent-encoding@2.3.2
	pin-project-lite@0.2.19
	pkg-config@0.3.34
	potential_utf@0.1.6
	predicates-core@1.0.10
	predicates-tree@1.0.13
	predicates@3.1.4
	proc-macro2@1.0.107
	quick-xml@0.42.0
	quinn-proto@0.11.19
	quinn-udp@0.5.16
	quinn@0.11.12
	quote@1.0.47
	r-efi@7.2.0
	rand@0.10.5
	rand_core@0.10.1
	rand_pcg@0.10.3
	regex-automata@0.4.19
	regex-syntax@0.8.12
	regex@1.13.2
	reqwest@0.13.5
	ring@0.17.14
	rustc-hash@2.1.5
	rustc_version@0.4.1
	rustix@1.1.7
	rustls-native-certs@0.8.5
	rustls-pki-types@1.16.0
	rustls-platform-verifier-android@0.2.0
	rustls-platform-verifier@0.7.1
	rustls-webpki@0.103.17
	rustls@0.23.49
	rustversion@1.0.23
	schannel@0.1.31
	scopeguard@1.2.0
	security-framework-sys@2.17.0
	security-framework@3.7.0
	semver@1.0.28
	serde@1.0.230
	serde_core@1.0.230
	serde_derive@1.0.230
	serde_json@1.0.157
	shlex@2.0.1
	simd-adler32@0.3.10
	simd_cesu8@1.2.1
	simdutf8@0.1.5
	similar@2.7.0
	slab@0.4.12
	smallvec@1.16.7
	snap@1.1.2
	socket2@0.6.7
	stable_deref_trait@1.2.1
	strsim@0.11.1
	subtle@2.6.1
	syn@2.0.119
	syn@3.0.10
	sync_wrapper@1.0.3
	synstructure@0.14.0
	sysinfo@0.38.4
	tempfile@3.27.0
	termtree@0.5.1
	thiserror-impl@2.0.24
	thiserror@2.0.24
	tinystr@0.8.5
	tinyvec@1.13.3
	tokio-macros@2.7.2
	tokio-rustls@0.26.6
	tokio-util@0.7.20
	tokio@1.55.0
	tower-http@0.6.11
	tower-layer@0.3.3
	tower-service@0.3.3
	tower@0.5.3
	tracing-attributes@0.1.32
	tracing-core@0.1.37
	tracing@0.1.45
	try-lock@0.2.5
	typed-path@0.13.0
	unicode-ident@1.0.27
	unicode-segmentation@1.14.0
	untrusted@0.9.0
	url@2.5.9
	utf8_iter@1.1.0
	utf8parse@0.2.2
	utf_types@1.0.0
	wait-timeout@0.2.1
	want@0.3.2
	wasi@0.11.1+wasi-snapshot-preview1
	wasm-bindgen-futures@0.4.80
	wasm-bindgen-macro-support@0.2.130
	wasm-bindgen-macro@0.2.130
	wasm-bindgen-shared@0.2.130
	wasm-bindgen@0.2.130
	web-sys@0.3.107
	web-time@1.1.0
	webpki-root-certs@1.0.12
	winapi-i686-pc-windows-gnu@0.4.0
	winapi-x86_64-pc-windows-gnu@0.4.0
	winapi@0.3.9
	windows-collections@0.3.2
	windows-core@0.62.2
	windows-future@0.3.2
	windows-implement@0.60.2
	windows-interface@0.59.3
	windows-link@0.100.0
	windows-link@0.101.0
	windows-link@0.2.1
	windows-numerics@0.3.1
	windows-result@0.4.1
	windows-strings@0.5.1
	windows-sys@0.101.0
	windows-sys@0.52.0
	windows-sys@0.61.2
	windows-targets@0.52.6
	windows-threading@0.2.1
	windows@0.62.2
	windows_aarch64_gnullvm@0.52.6
	windows_aarch64_msvc@0.52.6
	windows_i686_gnu@0.52.6
	windows_i686_gnullvm@0.52.6
	windows_i686_msvc@0.52.6
	windows_x86_64_gnu@0.52.6
	windows_x86_64_gnullvm@0.52.6
	windows_x86_64_msvc@0.52.6
	writeable@0.6.4
	yoke-derive@0.8.4
	yoke@0.8.4
	zerofrom-derive@0.1.8
	zerofrom@0.1.8
	zeroize@1.9.2
	zeroize_derive@1.5.0
	zerotrie@0.2.5
	zerovec-derive@0.11.7
	zerovec@0.11.9
	zip@9.10.1
	zlib-rs@0.6.10
	zmij@1.0.23
	zopfli@0.8.4
	zstd-safe@7.4.2
	zstd-sys@2.2.1+zstd.1.6.0
	zstd@0.13.6
"

inherit cargo

DESCRIPTION="Command-line converter for input method dictionaries"
HOMEPAGE="https://github.com/studyzy/imewlconverter"
SRC_URI="
	https://github.com/studyzy/imewlconverter/archive/v${PV}.tar.gz -> ${P}.tar.gz
	${CARGO_CRATE_URIS//https:/mirror+https:}
"

LICENSE="GPLNC-1.0"
# Dependent crate licenses
LICENSE+=" Apache-2.0 BSD ISC MIT Unicode-3.0 ZLIB"
SLOT="0"
KEYWORDS="~amd64"
# Upstream has not confirmed redistribution rights for the embedded code tables.
RESTRICT="bindist mirror"

DEPEND="app-arch/zstd:="
RDEPEND="${DEPEND}"
BDEPEND="virtual/pkgconfig"

QA_FLAGS_IGNORED="usr/bin/${PN}"

src_prepare() {
	default
	# Keep Cargo from resolving Slint and the other GUI-only dependencies.
	sed -i '\|"crates/imewl-gui",|d' Cargo.toml || die
}

src_configure() {
	export IMEWL_RELEASE_TAG="v${PV}"
	export ZSTD_SYS_USE_PKG_CONFIG=1
	cargo_src_configure
}

src_install() {
	dobin "$(cargo_target_dir)/${PN}"
	dodoc README.md NOTICE THIRD_PARTY_NOTICES.md
}
