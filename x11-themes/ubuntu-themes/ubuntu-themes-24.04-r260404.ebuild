# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
PYTHON_COMPAT=( python3_{12..15} )

UVER=
UREV=0ubuntu2

inherit gnome2 python-any-r1 ubuntu-versionator

DESCRIPTION="Monochrome icons for the Unity7 user interface (default icon theme)"
HOMEPAGE="https://launchpad.net/ubuntu-themes"
SRC_URI="${SRC_URI} $(uuri "${UFILE}-${UREV}.diff.gz")"

LICENSE="GPL-3 CC-BY-SA-3.0"
SLOT="0"
KEYWORDS="amd64"
IUSE="+optimize"
RESTRICT="binchecks strip test"

RDEPEND="
	x11-themes/adwaita-icon-theme
	x11-themes/adwaita-icon-theme-legacy
	x11-themes/hicolor-icon-theme
	x11-themes/humanity-icon-theme
	x11-themes/ubuntu-wallpapers
	x11-themes/yaru-theme[unity]
"
BDEPEND="
	${PYTHON_DEPS}
	optimize? (
		>=media-gfx/scour-0.36
		x11-misc/icon-naming-utils
	)
"

src_prepare() {
	## Add nemo nautilus-like theme ##
	cat "${FILESDIR}"/nemo.css >> \
		Ambiance/gtk-3.20/apps/nemo.css || die

	## Add widget fixes ##
	cat "${FILESDIR}"/gtk-widgets.css >> \
		Ambiance/gtk-3.20/gtk-widgets.css || die

	## Remove gtk2 theme ##
	rm -r {Amb,Rad}iance/gtk-2.0 || die

	ubuntu-versionator_src_prepare
}

src_configure() { :; }

src_install() {
	## Install icons ##
	insinto /usr/share/icons
	doins -r LoginIcons ubuntu-mono-dark ubuntu-mono-light

	## Add customized drop-down menu icon as "go-down-symbolic", ##
	##   the one from Adwaita theme is too dark since v3.30 ##
	doins -r "${FILESDIR}"/go-down-icon/*

	## Add Ambiance indicator-notifications icons ##
	doins -r "${FILESDIR}"/indicator-notifications/*

	# Optimize icons #
	if use optimize; then
		local x

		for x in "${ED}"/usr/share/icons/*/*/*/*.svg; do
			if [[ -f ${x} ]]; then
				scour -i "${x}" -o "${x}.tmp" 2>/dev/null && mv "${x}.tmp" "${x}" || rm "${x}.tmp"
			fi
		done

		for x in "${ED}"/usr/share/icons/*/*/*; do
			[[ -d ${x} ]] && "${BROOT}"/usr/libexec/icon-name-mapping -c "${x}"
		done
	fi

	## Install themes ##
	insinto /usr/share/themes
	doins -r Ambiance Radiance ubuntu-mobile

	## Remove broken symlinks ##
	find -L "${ED}" -type l -delete || die

	## Show the input-tablet icon of AdwaitaLegacy for csd-wacom, the icon of ##
	##   the Wacom panel of unity-control-center, in the icon themes of ##
	##   Ambiance and Radiance; Yaru and the other themes take csd-wacom from ##
	##   hicolor. The links point to another package, so they come after the ##
	##   removal of broken symlinks ##
	local theme
	for theme in ubuntu-mono-dark ubuntu-mono-light; do
		dosym -r /usr/share/icons/AdwaitaLegacy/48x48/legacy/input-tablet.png \
			/usr/share/icons/${theme}/apps/48/csd-wacom.png
	done

	einstalldocs
}
