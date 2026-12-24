# Copyright 2026 FantasmaGlad
# Distributed under the terms of the MIT License

EAPI=8

inherit optfeature xdg

DESCRIPTION="Viewer for the models and music of Dragon Quest Monsters: Joker"
HOMEPAGE="https://play.dqmj1.wiki"
RELEASE="https://github.com/FantasmaGlad/playdqmj1-client/releases/download/v${PV}"
SRC_URI="
	amd64? ( ${RELEASE}/playdqmj1-linux-x86_64.tar.gz -> ${P}-amd64.tar.gz )
	arm64? ( ${RELEASE}/playdqmj1-linux-aarch64.tar.gz -> ${P}-arm64.tar.gz )
"
S="${WORKDIR}"

LICENSE="Apache-2.0 BSD BSD-2 ISC MIT Unicode-3.0 ZLIB"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
RESTRICT="strip"

RDEPEND="
	dev-libs/wayland
	media-libs/alsa-lib
	media-libs/libglvnd
	media-libs/mesa
	media-libs/vulkan-loader
	>=sys-libs/glibc-2.34
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXi
	x11-libs/libxkbcommon[X]
"

QA_PREBUILT="usr/bin/playdqmj1"

src_install() {
	local tree=( playdqmj1-linux-* )
	dobin "${tree[0]}/bin/playdqmj1"
	insinto /usr/share
	doins -r "${tree[0]}"/share/{applications,metainfo}
	dodoc "${tree[0]}"/share/doc/playdqmj1/*
}

pkg_postinst() {
	xdg_pkg_postinst
	optfeature "choosing a ROM in a window" "sys-apps/xdg-desktop-portal" "gnome-extra/zenity"
}
