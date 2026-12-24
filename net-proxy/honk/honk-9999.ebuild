# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

LLVM_COMPAT=( 23 )
RUST_MIN_VER="1.99.1"
RUST_REQ_USE="llvm_targets_BPF(+),rust_sysroots_bpf(-)"
RUST_NEEDS_LLVM=1

inherit cargo git-r3 linux-info llvm-r2 optfeature systemd

DESCRIPTION="Transparent proxy based on eBPF, inspired by dae and sing-box"
HOMEPAGE="https://github.com/daeuniverse/honk"
EGIT_REPO_URI="https://github.com/daeuniverse/honk.git"

LICENSE="GPL-3"
SLOT="0"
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

src_unpack() {
	git-r3_src_unpack

	pushd "${S}" >/dev/null || die
	cargo_live_src_unpack

	# crates/honk-ebpf is outside the workspace and has its own Cargo.lock
	local offline=${ECARGO_OFFLINE:-${EVCS_OFFLINE}}
	CARGO_HOME="${PORTAGE_ACTUAL_DISTDIR:-${DISTDIR}}/cargo-registry" \
		"${CARGO}" vendor ${offline:+--offline} \
		--sync crates/honk-ebpf/Cargo.toml "${ECARGO_VENDOR}" >/dev/null || die
	popd >/dev/null || die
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
	if use native-api; then
		optfeature \
			"the web UI, served by setting experimental.native_api.ui to /usr/share/doona" \
			net-proxy/doona
		elog "This package does not embed doona: ui: embedded and ui: embedded-lite"
		elog "fail startup, so point experimental.native_api.ui at a doona directory."
	fi
}
