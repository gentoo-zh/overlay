# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# crates/honk-ebpf has its own Cargo.lock; the workspace crates are in the
# gentoo-deps crate tarball
CRATES="
	anyhow@1.0.105
	autocfg@1.5.1
	aya-build@0.2.1
	aya-ebpf-bindings@0.3.0
	aya-ebpf-cty@0.4.0
	aya-ebpf-macros@0.4.0
	aya-ebpf@0.3.0
	aya-log-common@0.3.0
	aya-log-ebpf-macros@0.3.0
	aya-log-ebpf@0.3.0
	aya-log-parser@0.3.0
	camino@1.2.6
	cargo-platform@0.3.3
	cargo_metadata@0.23.1
	darling@0.23.0
	darling_core@0.23.0
	darling_macro@0.23.0
	ident_case@1.0.1
	itoa@1.0.18
	libc@0.2.191
	memchr@2.8.3
	network-types@0.2.0
	num-derive@0.4.2
	num-traits@0.2.19
	num_enum@0.7.6
	num_enum_derive@0.7.6
	pastey@0.2.3
	proc-macro2@1.0.107
	quote@1.0.47
	rustc_version@0.4.1
	rustversion@1.0.23
	semver@1.0.28
	serde@1.0.229
	serde_core@1.0.229
	serde_derive@1.0.229
	serde_json@1.0.154
	strsim@0.11.1
	syn@2.0.119
	syn@3.0.9
	thiserror-impl@2.0.21
	thiserror@2.0.21
	unicode-ident@1.0.27
	which@8.0.6
	wincode-derive@0.4.6
	wincode@0.5.5
	zmij@1.0.23
"

declare -A GIT_CRATES=(
	[boring-sys]='https://github.com/Glassyiris/boring-sys;3beb573b65ecaa69b7eefe3c2fecd074b97facd2;boring-sys-%commit%'
	[quiche]='https://github.com/Glassyiris/quiche;05fae977205705b3cab8269ffb90aa726eaf3935;quiche-%commit%/quiche'
)

LLVM_COMPAT=( 23 )
RUST_MIN_VER="1.99.1"
RUST_REQ_USE="llvm_targets_BPF(+),rust_sysroots_bpf(-)"
RUST_NEEDS_LLVM=1

inherit cargo eapi9-ver linux-info llvm-r2 optfeature systemd

MY_VERSION="${PV/_alpha/-alpha.}"
MY_VERSION="${MY_VERSION/_beta/-beta.}"
MY_VERSION="${MY_VERSION/_rc/-rc.}"
MY_TAG="v${MY_VERSION}"
MY_COMMIT="a0d602b353ab565babcc724d18dbaa9d49783c53"

DESCRIPTION="Transparent proxy based on eBPF, inspired by dae and sing-box"
HOMEPAGE="https://github.com/daeuniverse/honk"
SRC_URI="
	https://github.com/daeuniverse/honk/archive/refs/tags/${MY_TAG}.tar.gz -> ${P}.tar.gz
	https://github.com/gentoo-zh/gentoo-deps/releases/download/${P}/${P}-crates.tar.xz
	${CARGO_CRATE_URIS}
"
S="${WORKDIR}/${PN}-${MY_VERSION}"

# rusqlite builds the bundled SQLite
LICENSE="GPL-3 public-domain"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 BSD BSD-2 CDLA-Permissive-2.0 ISC MIT MIT-0 Unicode-3.0 ZLIB
"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+clash-api +jemalloc +native-api test"
RESTRICT="!test? ( test )"

RDEPEND="
	app-alternatives/v2ray-geoip
	app-alternatives/v2ray-geosite
	jemalloc? ( !elibc_musl? ( dev-libs/jemalloc:= ) )
"
DEPEND="
	jemalloc? ( !elibc_musl? ( dev-libs/jemalloc:= ) )
"
BDEPEND="
	dev-build/cmake
	test? ( app-alternatives/v2ray-geosite )
	dev-vcs/git
	$(llvm_gen_dep '
		dev-util/bpf-linker[llvm_slot_${LLVM_SLOT}]
		llvm-core/clang:${LLVM_SLOT}
	')
"

PATCHES=(
	"${FILESDIR}"/honk-0.1.0_beta8-once-default.patch
	"${FILESDIR}"/honk-0.1.0_beta8-system-toolchain.patch
)

MINKV="6.12"

pkg_pretend() {
	local CONFIG_CHECK="
		~BPF ~BPF_SYSCALL ~BPF_JIT ~CGROUP_BPF ~DEBUG_INFO_BTF
		~NET_SCHED ~NET_CLS_ACT ~NET_XGRESS ~NET_NS
		~NF_TABLES ~NF_TABLES_INET ~NFT_CT ~NFT_QUEUE ~NETFILTER_NETLINK_QUEUE
	"
	use native-api && CONFIG_CHECK+=" ~FUNCTION_TRACER ~DYNAMIC_FTRACE"

	if kernel_is -lt ${MINKV//./ }; then
		ewarn "Kernel version at least ${MINKV} required"
	fi

	check_extra_config
}

pkg_setup() {
	llvm-r2_pkg_setup
	rust_pkg_setup
}

src_prepare() {
	default

	# cargo does not apply the GIT_CRATES [patch] tables to a source that
	# [patch.crates-io] introduces, so point those entries at the unpacked crates
	local crate dep
	for crate in "${!GIT_CRATES[@]}"; do
		dep=$(grep "^${crate} = " "${ECARGO_HOME}"/config.toml) || die
		sed -i "/^\[patch\.crates-io\]/,\$s;^${crate} = .*$;${dep};" Cargo.toml || die
	done
}

src_configure() {
	# aya-ebpf enables asm_experimental_arch on bpf targets
	local -x RUSTC_BOOTSTRAP=1
	# build.rs embeds these objects after checking the receipts written here
	cargo_env sh ci/ebpf-objects.sh build legacy-tc || die "eBPF build failed"

	cargo_src_configure
}

src_compile() {
	local -x CARGO_PROFILE_RELEASE_LTO=false
	# Gentoo bug #927338
	if use jemalloc && use !elibc_musl; then
		local -x CARGO_FEATURE_UNPREFIXED_MALLOC_ON_SUPPORTED_PLATFORMS=1
		local -x JEMALLOC_OVERRIDE="${ESYSROOT}/usr/$(get_libdir)"/libjemalloc.so
	fi
	# build.rs reads the version from GITHUB_REF, then git describe, which
	# finds no repository in the tarball
	local -x GITHUB_REF="refs/tags/${MY_TAG}"
	# datapath.tun refuses to start without the commit, which the tarball lacks
	local -x HONK_SOURCE_SHA="${MY_COMMIT}"

	local features=(
		ebpf rprx
		$(usev clash-api)
		$(usev jemalloc)
		$(usev native-api)
	)
	cargo_src_compile -p honk-core --no-default-features --features "${features[*]}"
	cargo_src_compile -p honk-tool
}

src_test() {
	# the geosite routing tests read geosite.dat from the source root
	ln -s "${BROOT}"/usr/share/v2ray/geosite.dat "${S}"/geosite.dat || die
	# these expect EACCES from a broadcast send, which needs a default route,
	# and get ENETUNREACH under network-sandbox
	local skip=(
		--skip proxy::wireguard::socket::tests::denied_outer_run_reports_only_to_the_observer_and_later_runs_still_send
		--skip socket_error::tests::direct_udp_reports_the_denied_send_destination
	)
	# cargo test rebuilds honk-core with the default features, which would
	# replace the binary src_install takes from the target directory
	cargo_src_test --target-dir "${WORKDIR}"/test-target -- "${skip[@]}"
}

src_install() {
	dobin "$(cargo_target_dir)"/honk-{core,tool}

	systemd_dounit install/honk-core.service
	newinitd "${FILESDIR}"/honk-core.initd honk-core
	newconfd "${FILESDIR}"/honk-core.confd honk-core

	insinto /etc/honk
	newins example.dae config.dae.example

	dosym -r /usr/share/v2ray/geosite.dat /usr/share/honk/geosite.dat
	dosym -r /usr/share/v2ray/geoip.dat /usr/share/honk/geoip.dat

	dodoc README.md
}

pkg_postinst() {
	if ver_replacing -lt 0.1.0_beta8; then
		ewarn "This version migrates /var/lib/honk/state/honk.db to a format that older"
		ewarn "versions refuse to start with, so back it up before starting honk-core."
		ewarn "UDP in URLTest, Fallback and Score groups now follows the group's TCP"
		ewarn "choice; set tcp_udp_affinity: false in a group for the old behavior."
	fi

	if use native-api; then
		optfeature \
			"the web UI, served by setting experimental.native_api.ui to /usr/share/doona" \
			net-proxy/doona
		elog "This package does not embed doona: ui: embedded and ui: embedded-lite"
		elog "fail startup, so point experimental.native_api.ui at a doona directory."
	fi
}
