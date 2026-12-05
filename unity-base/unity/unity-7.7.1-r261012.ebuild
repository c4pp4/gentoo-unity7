# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
DISTUTILS_EXT=1
DISTUTILS_OPTIONAL=1
DISTUTILS_SINGLE_IMPL=1
DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..15} )

UVER=+26.04.20260306
UREV=0ubuntu3

inherit gnome2 distutils-r1 cmake pam systemd ubuntu-versionator

DESCRIPTION="The Ubuntu Unity Desktop"
HOMEPAGE="https://launchpad.net/unity"
SRC_URI="$(uuri "${UFILE}-${UREV}.tar.xz")"
S="${WORKDIR}/${PN}"

LICENSE="GPL-3 LGPL-3"
SLOT="0"
KEYWORDS="amd64"
IUSE="bfb2013 bfb2023 classic-dash classic-launcher classic-panel debug gles2 +hud pch systemd systray +uwidgets"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RESTRICT="test"

COMMON_DEPEND="
	>=app-accessibility/at-spi2-core-2.46.0:2
	>=dev-libs/appstream-glib-0.5.1
	>=dev-libs/dee-1.2.6:0=[${PYTHON_SINGLE_USEDEP}]
	>=dev-libs/glib-2.70:2
	>=dev-libs/ido-13.10.0:0=
	>=dev-libs/json-glib-1.5.2
	>=dev-libs/libdbusmenu-0.4.2[gtk3]
	>=dev-libs/libindicator-0.12.2:3
	>=dev-libs/libsigc++-2.8.0:2
	>=dev-libs/libunity-7.1.4:0=[${PYTHON_SINGLE_USEDEP}]
	>=dev-libs/libunity-misc-4.0.4:0=
	>=gnome-extra/zeitgeist-0.9.9[${PYTHON_SINGLE_USEDEP}]
	media-libs/libglvnd[X]
	>=sys-libs/pam-0.99.7.1
	>=unity-base/bamf-0.5.3:0=
	>=unity-base/compiz-0.9.13.1:0=[gles2=,${PYTHON_SINGLE_USEDEP}]
	>=unity-base/gsettings-ubuntu-touch-schemas-0.0.7
	>=unity-base/nux-4.0.6:0=[debug?,gles2=]
	>=unity-base/unity-settings-daemon-15.04.1
	>=x11-libs/cairo-1.14.0
	>=x11-libs/gtk+-3.19.12:3[introspection]
	>=x11-libs/libnotify-0.7.0
	>=x11-libs/libXfixes-5.0.1
	>=x11-libs/libXi-1.7.1.901
	>=x11-libs/pango-1.22.0

	!gles2? ( >=media-libs/glewmx-1.13.0-r260402:0= )
	uwidgets? ( x11-libs/libXinerama )

	${PYTHON_DEPS}
"
RDEPEND="${COMMON_DEPEND}
	gnome-base/dconf
	gnome-extra/nemo
	sys-apps/dbus[systemd?,X]
	sys-auth/polkit-pkla-compat
	unity-base/session-shortcuts
	unity-base/unity-control-center
	unity-base/unity-language-pack
	unity-base/unity-greeter
	unity-indicators/unity-indicators-meta
	unity-lens/unity-lens-meta
	>=x11-libs/gdk-pixbuf-2.22.0:2
	>=x11-libs/libX11-1.2.99.901
	x11-libs/libXext
	x11-libs/libXrender
	x11-misc/notify-osd
	>=x11-themes/unity-asset-pool-0.8.18

	hud? ( unity-base/hud )
	uwidgets? (
		$(python_gen_cond_dep '
			dev-python/pillow[${PYTHON_USEDEP}]
			dev-python/psutil[${PYTHON_USEDEP}]
			dev-python/pydbus[${PYTHON_USEDEP}]
		')
	)

	$(python_gen_cond_dep 'dev-python/pygobject:3[${PYTHON_USEDEP}]')
"
DEPEND="${COMMON_DEPEND}
	dev-libs/boost
	>=dev-libs/xpathselect-1.4
	gnome-base/gsettings-desktop-schemas
	gnome-base/gnome-desktop:3=
	>=unity-base/geis-2.0.10
	x11-libs/startup-notification
"
BDEPEND="
	dev-libs/libxslt
	>=dev-util/intltool-0.35.0
	virtual/pkgconfig

	uwidgets? ( ${DISTUTILS_DEPS} )

	${PYTHON_DEPS}
"

PATCHES=(
	"${FILESDIR}"/add-nemo-support.patch
	"${FILESDIR}"/add-unity-version-xml.patch
	"${FILESDIR}"/draw-rounded-shadow-around-menus.patch
	"${FILESDIR}"/fix-dash-preview-thumbnails.patch
	"${FILESDIR}"/fix-invalid-escape-sequences.patch
	"${FILESDIR}"/fix-recently-used-tracking-for-DBusActivatable-apps.patch
	"${FILESDIR}"/follow-gtk-theme-set-after-start.patch
	"${FILESDIR}"/lockscreen-spawn-panel-service-without-systemd.patch
	"${FILESDIR}"/prevent-compiz-segfault-by-guarding-pthread_join.patch
	"${FILESDIR}"/prevent-duplicate-reboot-shutdown-dialog.patch
	"${FILESDIR}"/redraw-centered-title-when-menus-show-or-hide.patch
	"${FILESDIR}"/redraw-title-bar-when-menus-change.patch
	"${FILESDIR}"/remove-all-code-related-to-online-search.patch
	"${FILESDIR}"/revert-unwanted-ubuntu-unity-changes.patch
	"${FILESDIR}"/set-desktop-name.patch
)

wrap_distutils() {
	pushd uwidgets >/dev/null || die
		distutils-r1_${1}
	popd >/dev/null || die
}

src_prepare() {
	if use classic-dash; then
		# Classic horizontal Dash with bottom scope bar #
		eapply "${FILESDIR}"/classic-dash.patch
	else
		# Tweak preview width #
		sed -i \
			-e "/preview_width =/{s/770/700/}" \
			unity-shared/PreviewStyle.cpp || die
		grep -Fq "const RawPixel preview_width = 700_em;" unity-shared/PreviewStyle.cpp || die

		# Dash and Hud border fixes #
		eapply "${FILESDIR}"/dash-and-hud-border-fixes.patch
	fi

	if use classic-panel; then
		# Classic non-transparent panel with shadow, height and spacing #
		eapply "${FILESDIR}"/classic-panel.patch
	else
		# Transparent panel fixes #
		eapply "${FILESDIR}"/transparent-panel-fixes.patch
	fi

	# Classic Launcher and shutdown dialog #
	use classic-launcher && eapply "${FILESDIR}"/classic-launcher.patch

	# Classic Dash home button on a tile in the Launcher color #
	use bfb2013 && eapply "${FILESDIR}"/bfb2013.patch

	use hud || eapply "${FILESDIR}"/disable-hud.diff

	# Preprocessor fixes #
	if use pch; then
		sed -i '/#include <functional>/a #include <cstdint>' UnityCore/pch/unitycore_pch.hh || die
		sed -i '/#include <memory>/a #include <algorithm>' unity-shared/pch/unity-shared_pch.hh || die
	else
		sed -i '/#include "GLibWrapper.h"/a #include <iostream>' UnityCore/GLibWrapper.cpp || die
		sed -i '/#include <functional>/a #include <string>' UnityCore/GLibSource.h || die
		sed -i '/#include "GLibWrapper.h"/a #include <vector>' UnityCore/ScopeData.h || die
		sed -i '/#include <NuxCore\/Property.h>/a #include <vector>' unity-shared/ThemeSettings.h || die
		sed -i '/#include <map>/a #include <cstdint>' UnityCore/Variant.h || die
		sed -i '/#include <glib.h>/a #include <cstdint>' unity-shared/IntrospectionData.h || die
		sed -i '/#include <vector>/a #include <algorithm>' unity-shared/DecorationStyle.h || die
		sed -i '/#include "FileManager.h"/a #include <algorithm>' unity-shared/GnomeFileManager.h || die
		sed -i '/#include "Indicator.h"/a #include <algorithm>' UnityCore/AppmenuIndicator.h || die
		sed -i '/#include "Scopes.h"/a #include <algorithm>' UnityCore/GSettingsScopes.h || die
		sed -i '/#include "Scope.h"/a #include <algorithm>' UnityCore/Scopes.h || die
		sed -i '/#include <memory>/a #include <cstdint>' UnityCore/{ActionHandle,GLibDBusNameWatcher,GLibSource,IndicatorEntry}.h || die
	fi

	# see https://launchpad.net/bugs/974480 #
	if use systray; then
		sed -i \
			-e "s/bool accept = FilterTray(title.Str(), res_name.Str(), res_class.Str());/bool accept = true;/" \
			panel/PanelTray.cpp || die
		grep -Fq "bool accept = true;" panel/PanelTray.cpp || die
	fi

	# Setup Unity side launcher default applications #
	sed -i \
		-e "s/org.gnome.Nautilus/nemo/" \
		-e "/firefox/r ${FILESDIR}/www-clients" \
		-e '/ubiquity/d' \
		-e '/org.gnome.Software/d' \
		data/com.canonical.Unity.gschema.xml || die
	grep -Fq "'application://nemo.desktop'" data/com.canonical.Unity.gschema.xml || die
	grep -Fq "'application://firefox-esr.desktop'" data/com.canonical.Unity.gschema.xml || die
	! grep -q "ubiquity\|org.gnome.Software" data/com.canonical.Unity.gschema.xml || die

	# Change ubuntu to unity #
	sed -i \
		-e 's:SESSION=ubuntu:SESSION=unity:g' \
		{data/unity7.conf.in,services/unity-panel-service.conf.in} || die
	! grep -Fq "SESSION=ubuntu" {data/unity7.conf.in,services/unity-panel-service.conf.in} || die

	sed -i \
		-e 's:ubuntu.session:unity.session:g' \
		-e 's:gnome-session:cinnamon-session:g' \
		tools/{systemd,upstart}-prestart-check || die
	grep -Fq "/usr/share/cinnamon-session/sessions/unity.session" tools/systemd-prestart-check || die

	# Don't kill -9 unity-panel-service when launched using PANEL_USE_LOCAL_SERVICE env variable #
	#  It slows down the launch of unity-panel-service in lockscreen mode #
	sed -i \
		-e '/killall -9 unity-panel-service/,+1 d' \
		UnityCore/DBusIndicators.cpp || die
	! grep -Fq "killall -9 unity-panel-service" UnityCore/DBusIndicators.cpp || die

	# Stop unity-panel-service before the indicator services #
	#  It re-activates them via D-Bus while they are stopping #
	sed -i \
		-e "/^After=/{s/$/ indicator-application.service indicator-bluetooth.service indicator-datetime.service indicator-keyboard.service indicator-messages.service indicator-power.service indicator-printers.service indicator-session.service indicator-sound.service/}" \
		services/unity-panel-service.service.in || die
	grep -q "^After=unity7.service indicator-application.service .* indicator-sound.service$" services/unity-panel-service.service.in || die

	# unity-base/unity-gtk-module is replaced by x11-misc/appmenu-gtk-module #
	sed -i \
		-e 's:unity-gtk-module.service ::' \
		data/unity7.service.in || die
	! grep -Fq "unity-gtk-module.service" data/unity7.service.in || die

	# Fix build.ninja: lexing error #
	sed -i \
		-e '/echo "/{s/"/\\"/g}' \
		-e '/bzr log/{s/"/\\"/g}' \
		-e 's/\\n/\\\\n/' \
		CMakeLists.txt || die

	# Exp #1: Clean up pam file installation as used in lockscreen (LP# 1305440), provide own pam, see src_install #
	# Exp #2: Disable recompiling GSettings schemas inside sandbox #
	sed -i \
		-e "/(pam)/d" \
		-e "/Compiling GSettings schemas/,+1 d" \
		data/CMakeLists.txt || die
	! grep -q "(pam)\|Compiling GSettings schemas" data/CMakeLists.txt || die

	# Fix libdir #
	sed -i \
		-e "s:/usr/lib/:/usr/$(get_libdir)/:" \
		tools/compiz-profile-selector.in || die
	grep -Fq "/usr/$(get_libdir)/nux/unity_support_test" tools/compiz-profile-selector.in || die

	# Use 12px font size for multirange filter option #
	sed -i \
		-e "/const int FONT_SIZE_PX/{s/10/12/}" \
		dash/FilterMultiRangeButton.cpp || die
	grep -Fq "const int FONT_SIZE_PX = 12;" dash/FilterMultiRangeButton.cpp || die

	# Fix warning: the address of ‘nux::Event::text’ will never be NULL #
	sed -i \
		-e "s/event->text && //" \
		a11y/unity-util-accessible.cpp || die

	# Remove upstart integration #
	sed -i "/[Uu]pstart/d" lockscreen/LockScreenController.{cpp,h} || die

	python_fix_shebang tools

	if use uwidgets; then
		python_fix_shebang uwidgets
		wrap_distutils ${FUNCNAME}
	fi

	ubuntu-versionator_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DBUILD_GLES=$(usex gles2 ON OFF)
		-DCMAKE_INSTALL_LOCALSTATEDIR="${EPREFIX}/var"
		-DCMAKE_INSTALL_LIBDIR=$(get_libdir)
		-DCMAKE_INSTALL_PREFIX="${EPREFIX}/usr"
		-DCMAKE_INSTALL_SYSCONFDIR="${EPREFIX}/etc"
		-DCOMPIZ_BUILD_WITH_RPATH=OFF
		-DCOMPIZ_PACKAGING_ENABLED=ON
		-DCOMPIZ_PLUGIN_INSTALL_TYPE=package
		-DENABLE_UNIT_TESTS=OFF
		-DI18N_SUPPORT=OFF
		-DUNITY_RELEASE="26.10 Stonking"
		-Duse_pch=$(usex pch ON OFF)
		-Wno-dev
	)
	CMAKE_BUILD_TYPE="None" cmake_src_configure

	use uwidgets && wrap_distutils ${FUNCNAME}
}

src_compile() {
	cmake_src_compile
	use uwidgets && wrap_distutils ${FUNCNAME}
}

src_install() {
	cmake_src_install

	if use debug; then
		exeinto /etc/X11/xinit/xinitrc.d/
		doexe "${FILESDIR}/99unity-debug"
	fi

	if use bfb2013; then
		# Classic Dash home button since 2013 #
		rm "${ED}"/usr/share/unity/icons/launcher_bfb.svg || die
	elif use bfb2023; then
		# Ubuntu Unity Dash home button since 2023 #
		:
	else
		# Gentoo Unity⁷ Dash home button #
		insinto /usr/share/unity/icons
		doins "${FILESDIR}/branding/launcher_bfb.svg"
	fi

	# Hide centered logo on lock-screen of secondary monitors (transparent 1x1 px image) #
	insinto /usr/share/unity/icons
	newins "${FILESDIR}/branding/empty_cof.png" lockscreen_cof.png

	# Dash and Hud border #
	doins "${FILESDIR}/resources/dash_bottom_border_tile.png"
	doins "${FILESDIR}/resources/dash_bottom_left_corner.png"
	doins "${FILESDIR}/resources/dash_bottom_left_corner_mask.png"
	doins "${FILESDIR}/resources/dash_bottom_right_corner.png"
	doins "${FILESDIR}/resources/dash_left_tile.png"
	doins "${FILESDIR}/resources/dash_right_border_tile.png"
	doins "${FILESDIR}/resources/dash_top_edge.png"
	doins "${FILESDIR}/resources/dash_top_right_corner.png"
	doins "${FILESDIR}/resources/dash_top_right_corner_mask.png"
	doins "${FILESDIR}/resources/dash_top_tile.png"

	# Dash sheen over the panel and the Launcher, gradient behind the Dash filters #
	if use classic-dash; then
		doins "${FILESDIR}/resources/dash_sheen.png"
		doins "${FILESDIR}/resources/refine_gradient_dash.png"
	fi

	# Panel shadow #
	use classic-panel && doins "${FILESDIR}/resources/panel_shadow.png"

	exeinto /etc/X11/xinit/xinitrc.d/
	doexe "${FILESDIR}/70im-config"			# Configure input method (xim/ibus)
	doexe "${FILESDIR}/99unity-session"	# Unity session environment setup and 'startx' launcher

	# Launch Unity shell and panel service via cinnamon-session (XDG autostart) #
	#  When cinnamon-session runs as a systemd service, it skips these files #
	#  (X-GNOME-HiddenUnderSystemd) and the systemd user units start them #
	exeinto /usr/libexec
	doexe "${FILESDIR}"/unity7-compiz-launcher

	insinto /etc/xdg/autostart
	doins "${FILESDIR}"/unity7-compiz.desktop
	doins "${FILESDIR}"/unity-panel-service.desktop

	sed -i \
		-e "s:@UNITY_LIBDIR@:/usr/$(get_libdir)/unity:g" \
		"${ED}"/usr/libexec/unity7-compiz-launcher \
		"${ED}"/etc/xdg/autostart/unity-panel-service.desktop || die
	! grep -Fq "@UNITY_LIBDIR@" \
		"${ED}"/usr/libexec/unity7-compiz-launcher \
		"${ED}"/etc/xdg/autostart/unity-panel-service.desktop || die

	# Create /etc/pam.d/unity #
	pamd_mimic system-local-login ${PN} auth account session

	# Set base desktop user privileges #
	insinto /var/lib/polkit-1/localauthority/10-vendor.d
	doins "${FILESDIR}/com.ubuntu.desktop.pkla"
	fowners root:polkitd /var/lib/polkit-1/localauthority/10-vendor.d/com.ubuntu.desktop.pkla

	# Make 'unity-session.target' systemd user unit auto-start 'unity7.service' #
	dosym -r $(systemd_get_userunitdir)/unity7.service \
		$(systemd_get_userunitdir)/unity-session.target.requires/unity7.service
	dosym -r $(systemd_get_userunitdir)/unity-settings-daemon.service \
		$(systemd_get_userunitdir)/unity-session.target.wants/unity-settings-daemon.service
	use hud && dosym -r $(systemd_get_userunitdir)/window-stack-bridge.service \
		$(systemd_get_userunitdir)/unity-session.target.wants/window-stack-bridge.service

	unity-panel-service_dosym() {
		local x
		for x in $2; do
			dosym -r $(systemd_get_userunitdir)/indicator-${x}.service \
				$(systemd_get_userunitdir)/$1.service.wants/indicator-${x}.service
		done
	}
	# Top panel systemd indicator services required for unity-panel-service #
	unity-panel-service_dosym "unity-panel-service" \
		"application bluetooth datetime keyboard messages power printers session sound"
	# Top panel systemd indicator services required for unity-panel-service-lockscreen #
	unity-panel-service_dosym "unity-panel-service-lockscreen" \
		"datetime keyboard power session sound"

	insinto /usr/lib/compiz/migration
	doins tools/convert-files/*.convert

	dosym -r /usr/share/gnome-control-center/keybindings/50-unity-launchers.xml \
		/usr/share/unity-control-center/keybindings/50-unity-launchers.xml

	if use uwidgets; then
		wrap_distutils ${FUNCNAME}
		python_optimize

		insinto /etc/xdg/autostart
		doins uwidgets/uwidgets-runner.desktop

		insinto /usr/share/unity/widgets
		doins -r uwidgets/official-widgets/*
	fi
}

pkg_postinst() {
	ubuntu-versionator_pkg_postinst

	if use uwidgets; then
		echo
		elog "To install the official widgets, copy them"
		elog "from /usr/share/unity/widgets to the user's"
		elog "~/.local/share/unity/widgets folder."
	fi

	echo
	elog "If you use a custom ~/.xinitrc with startx, add the following"
	elog "to the top of your ~/.xinitrc file to ensure that all needed"
	elog "services are started:"
	elog
	elog '#!/bin/sh'
	elog
	elog 'export XSESSION=unity'
	elog 'export XDG_CURRENT_DESKTOP=Unity:Unity7'
	elog
	elog 'if [ -d /etc/X11/xinit/xinitrc.d ] ; then'
	elog '    for f in /etc/X11/xinit/xinitrc.d/?* ; do'
	elog '        [ -x "$f" ] && . "$f"'
	elog '    done'
	elog '    unset f'
	elog 'fi'
	echo
}
