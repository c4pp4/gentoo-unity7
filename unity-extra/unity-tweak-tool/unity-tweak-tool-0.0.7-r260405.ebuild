# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
DISTUTILS_SINGLE_IMPL=1
DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..15} )

UVER=+
UREV=0ubuntu12

inherit desktop gnome2 distutils-r1 ubuntu-versionator

DESCRIPTION="Configuration manager for the Unity7 user interface"
HOMEPAGE="https://launchpad.net/unity-tweak-tool"
SRC_URI="${SRC_URI} $(uuri "${UFILE}-${UREV}.debian.tar.xz")"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="amd64"
IUSE="+bluetooth +files +hud"
RESTRICT="test"

RDEPEND="
	gnome-base/dconf
	x11-misc/notify-osd
	>=unity-base/unity-6.8
	x11-libs/gtk+:3[introspection]

	$(python_gen_cond_dep '
		dev-python/dbus-python[${PYTHON_USEDEP}]
		dev-python/pycairo[${PYTHON_USEDEP}]
		dev-python/pygobject:3[${PYTHON_USEDEP}]
		dev-python/pyxdg[${PYTHON_USEDEP}]
	')
"
BDEPEND="
	$(python_gen_cond_dep '
		dev-python/python-distutils-extra[${PYTHON_USEDEP}]
	')
"
PDEPEND="
	bluetooth? ( unity-indicators/unity-indicators-meta[bluetooth] )
	files? ( unity-lens/unity-lens-meta[files] )
	hud? ( unity-base/unity[hud] )
"

PATCHES=(
	# Include /usr/share/cursors/xorg-x11/ in the cursor theme search paths, because #
	#  Gentoo installs cursor themes in both /usr/share/cursors/xorg-x11/ and /usr/share/icons/ #
	"${FILESDIR}"/xorg-cursor-themes-path.diff

	# Also set com.canonical.Unity.Interface cursor-scale-factor for large cursors. #
	#  Unity computes the com.ubuntu.user-interface.desktop cursor-size, which #
	#  unity-settings-daemon uses, from it and overwrites it at every start #
	"${FILESDIR}"/unity-cursor-scale-factor.diff

	# Remove the 'Search online sources' option. The Dash no longer searches #
	#  online sources #
	"${FILESDIR}"/remove-online-search.diff

	# Remove the 'Show "More Suggestions"' option. The applications lens no #
	#  longer suggests apps from the Software Center #
	"${FILESDIR}"/remove-more-suggestions.diff
)

src_prepare() {
	# Make Unity Tweak Tool appear in unity-control-center #
	sed -i \
		-e 's:Categories=.*:Categories=Settings;X-GNOME-Settings-Panel;X-GNOME-PersonalSettings;X-Unity-Settings-Panel;:' \
		-e 's: %f::' \
		-e '/Actions=/{:a;n;/^$/!ba;i\X-Unity-Settings-Panel=unitytweak' -e '}' \
		unity-tweak-tool.desktop.in || die
	grep -qx "X-Unity-Settings-Panel=unitytweak" unity-tweak-tool.desktop.in || die

	# Fix Missing parentheses in call to 'print' #
	sed -i \
		-e "s/context.CurrentProfile.Name/(context.CurrentProfile.Name)/" \
		notes/wizardry.py || die
	grep -Fq "(context.CurrentProfile.Name)" notes/wizardry.py || die

	# Exp #1: Fix /usr/share/unity-tweak-tool path #
	# Exp #2: Disable recompiling GSettings schemas #
	sed -i \
		-e "/target_pkgdata =/{s:target_data:'${EPREFIX}/usr/':}" \
		-e "/compile_schemas(self/d" \
		setup.py || die
	grep -Fq "'${EPREFIX}/usr/'" setup.py || die
	! grep -Fq "compile_schemas(self" setup.py || die

	# List the themes that the Appearance panel of unity-control-center #
	#  offers. Upstream lists the themes that have the gtk-2.0, gtk-3.0 and #
	#  metacity-1 directories, and none of them has all three #
	sed -i \
		-e "s/required=\[.*]/required=['Adwaita','Ambiance','Radiance','HighContrast','Yaru','Yaru-dark']/" \
		-e "/for req in required/s/if all(.*):/if os.path.split(theme[1])[1] in required:/" \
		UnityTweakTool/section/spaghetti/theme.py || die
	grep -Fq "required=['Adwaita','Ambiance','Radiance','HighContrast','Yaru','Yaru-dark']" \
		UnityTweakTool/section/spaghetti/theme.py || die
	grep -Fq "if os.path.split(theme[1])[1] in required:" \
		UnityTweakTool/section/spaghetti/theme.py || die

	# Remove Apport support #
	rm debian/source_unity-tweak-tool.py || die

	if ! use bluetooth; then
		sed -i \
			-e "/indicator.bluetooth/d" \
			UnityTweakTool/section/spaghetti/gsettings.py || die
		! grep -Fq "indicator.bluetooth" UnityTweakTool/section/spaghetti/gsettings.py || die
	fi

	if ! use files; then
		sed -i \
			-e "/FilesLens/d" \
			UnityTweakTool/section/spaghetti/gsettings.py || die
		! grep -Fq "FilesLens" UnityTweakTool/section/spaghetti/gsettings.py || die
	fi

	# Remove HUD support #
	! use hud && eapply "${FILESDIR}"/remove-hud.diff

	ubuntu-versionator_src_prepare
}

src_install() {
	distutils-r1_src_install
	python_optimize

	# Fix /usr/share/applications path #
	local pysite="${D}$(python_get_sitedir)"
	newmenu "${pysite}"/usr/share/applications/extras-"${PN}".desktop \
		"${PN}".desktop
	rm "${pysite}"/usr/share/applications/extras-"${PN}".desktop || die
	rmdir "${pysite}"/usr/share/applications "${pysite}"/usr/share "${pysite}"/usr || die

	exeinto /etc/X11/xinit/xinitrc.d
	doexe "${FILESDIR}/95-xcursor-theme"

	rm -r "${ED}/usr/share/doc/${PN}" || die
}
