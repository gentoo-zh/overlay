# Copyright 2027 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit shell-completion unpacker

DESCRIPTION="Terminal-based AI coding agent by SpaceXAI"
HOMEPAGE="https://grok.com/product/build"
SRC_URI="
	amd64? ( https://x.ai/cli/unified/agent-host-${PV}-linux-x86_64.zst -> ${P}-amd64.zst )
	arm64? ( https://x.ai/cli/unified/agent-host-${PV}-linux-aarch64.zst -> ${P}-arm64.zst )
"
S="${WORKDIR}"

LICENSE="SpaceXAI"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
RESTRICT="bindist mirror strip"

BDEPEND="$(unpacker_src_uri_depends)"

QA_PREBUILT="usr/bin/agent-host"

src_compile() {
	export GROK_DISABLE_AUTOUPDATER=1

	mv "${P}-${ARCH}" agent-host || die
	chmod +x agent-host || die
	ln -s agent-host grok || die

	./grok completions bash > grok.bash || die
	./grok completions fish > grok.fish || die
	./grok completions zsh > _grok || die
}

src_install() {
	dobin agent-host
	dosym agent-host /usr/bin/grok

	newbashcomp grok.bash grok
	dofishcomp grok.fish
	dozshcomp _grok

	insinto /etc/grok
	doins "${FILESDIR}/requirements.toml"
}
