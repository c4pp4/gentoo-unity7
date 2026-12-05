# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
GNOME2_EAUTORECONF="yes"

UVER=+23.04.20230220
UREV=0ubuntu16

inherit gnome2 ubuntu-versionator vala

DESCRIPTION="Unity Desktop Configuration Tool"
HOMEPAGE="https://wiki.ubuntu.com/Unity"
SRC_URI="$(uuri "${UFILE}-${UREV}.tar.gz")"
S="${WORKDIR}/${P}${UVER}"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="amd64"
IUSE="+accessibility +bluetooth +colord +cups +gnome-online-accounts +input_devices_wacom +kerberos +networkmanager +sharing +v4l vnc"
REQUIRED_USE="vnc? ( sharing )"
RESTRICT="test"

COMMON_DEPEND="
	>=app-i18n/ibus-1.5.31[vala]
	>=dev-libs/glib-2.39.91:2
	>=dev-libs/libpwquality-1.1.0
	>=dev-libs/libtimezonemap-0.4.5
	>=dev-libs/libxml2-2.7.4:2
	dev-util/desktop-file-utils
	>=gnome-base/gnome-desktop-3.27.3:3=
	>=gnome-base/gnome-menus-3.2.0.1:3
	>=gnome-base/gsettings-desktop-schemas-3.15.4
	>=gnome-base/libgnomekbd-3.5.90
	>=gnome-base/libgtop-2.22.3:2=
	>=media-libs/libcanberra-0.25[pulseaudio]
	>=media-libs/libcanberra-gtk3-0.25
	>=media-libs/libpulse-2.0[glib]
	>=net-libs/geonames-0.1
	>=sys-apps/accountsservice-0.6.34:=
	sys-auth/polkit[gtk]
	>=sys-power/upower-0.99.1:=
	>=unity-base/unity-settings-daemon-15.04.1[colord?,input_devices_wacom?]
	unity-indicators/indicator-datetime
	>=x11-libs/gdk-pixbuf-2.23.0:2
	>=x11-libs/gtk+-3.16.2:3
	>=x11-libs/libnotify-0.7.3:=
	x11-libs/libX11

	colord? ( >=x11-misc/colord-1.4.3:=[vala] )
	cups? (
		>=net-print/cups-1.6.0
		net-print/cups-meta
	)
	gnome-online-accounts? ( gnome-extra/gnome-online-accounts-gtk )
	input_devices_wacom? ( >=dev-libs/libwacom-1.1 )
	kerberos? ( >=app-crypt/mit-krb5-1.8 )
	networkmanager? (
		>=net-libs/libnma-1.2.0[vala]
		>=net-misc/modemmanager-0.7.991[vala]
		>=net-misc/networkmanager-1.2.0[vala]
	)
	v4l? ( >=media-video/cheese-3.18.0 )
"
RDEPEND="${COMMON_DEPEND}
	>=app-accessibility/at-spi2-core-2.46.0:2
	app-text/iso-codes
	gnome-extra/cinnamon-desktop
	gnome-extra/polkit-gnome
	gui-libs/gdk-pixbuf-loader-webp
	>=media-libs/fontconfig-2.12.6:1.0
	media-libs/libglvnd
	>=unity-base/gsettings-ubuntu-touch-schemas-0.0.1
	>=x11-libs/cairo-1.10.0
	>=x11-libs/libXi-1.2.99.4
	>=x11-libs/pango-1.18.0
	x11-themes/adwaita-icon-theme

	accessibility? ( gnome-extra/mousetweaks )
	cups? (
		app-admin/system-config-printer
		net-print/cups-pk-helper
	)
	sharing? (
		gnome-extra/gnome-user-share
		net-misc/openssh
		net-misc/rygel
		vnc? ( net-misc/vino )
	)
"
DEPEND="${COMMON_DEPEND}
	app-text/iso-codes
	x11-libs/libXi

	bluetooth? ( net-wireless/gnome-bluetooth:3= )
"
BDEPEND="
	app-text/docbook-xsl-stylesheets
	dev-libs/libxslt
	dev-util/glib-utils
	>=dev-util/intltool-0.37.1
	gnome-base/gnome-common
	virtual/pkgconfig

	$(vala_depend)
"
PDEPEND="
	gnome-extra/activity-log-manager

	bluetooth? ( unity-indicators/indicator-bluetooth )
"

PATCHES=(
	"${FILESDIR}"/01-langselector.patch # Based on g-c-c v3.24 Region & Language panel
	"${FILESDIR}"/02-optional-bt-colord-kerberos-wacom.patch
	"${FILESDIR}"/appearance-ignore_screenshots_from_mate_screenshot.patch
	"${FILESDIR}"/appearance-process_filename_dark_files.patch
	"${FILESDIR}"/appearance-render_static_preview_once.patch
	"${FILESDIR}"/network-fix-hotspot-button-state.patch
	"${FILESDIR}"/network-handle-missing-rfkill-plugin.patch
	"${FILESDIR}"/sharing-fix_translation.patch
	"${FILESDIR}"/shell-fix_theme_selection_and_hover.patch
	"${FILESDIR}"/use-cinnamon-schema-for-idle-delay.patch
)

src_prepare() {
	use cups && eapply "${FILESDIR}"/printers-fix_launcher.patch

	# Don't build Network panel automagically #
	if ! use networkmanager; then
		sed -i \
			-e "s/\[have_networkmanager=yes\]/[have_networkmanager=no]/" \
			configure.ac || die
		grep -Fq "[have_networkmanager=no], have_networkmanager=no)" configure.ac || die
	fi

	# Use Gentoo's libexecdir for the legacy IBus setup tools #
	sed -i \
		-e '/LEGACY_IBUS_SETUP_DIR/{s:"/usr/lib/ibus":"/usr/libexec":}' \
		panels/region/gnome-region-panel-input.c || die
	grep -Fq '#define LEGACY_IBUS_SETUP_DIR "/usr/libexec"' panels/region/gnome-region-panel-input.c || die

	# Install only online-accounts icons #
	if use gnome-online-accounts; then
		sed -i \
			-e "s:online-accounts:online-accounts/icons:" \
			panels/Makefile.am || die
		grep -Fqx "SUBDIRS += online-accounts/icons" panels/Makefile.am || die
	fi

	# Branding #
	cp "${FILESDIR}"/branding/UnityLogo.svg panels/info/GnomeLogoVerticalMedium.svg || die
	sed -i \
		-e 's/"distributor"/"release"/' \
		-e "s/%s.%s.%s/%s.%s.%s (%s)/" \
		-e "/%s.%s.%s/{s/micro/micro, data->distributor/}" \
		-e "/gtk_widget_hide (WID (\"version_label\")/d" \
		-e "s:gnome/gnome:unity/unity:" \
		panels/info/cc-info-panel.c || die
	grep -Fq 'g_str_equal (element_name, "release")' panels/info/cc-info-panel.c || die
	grep -Fq '"%s.%s.%s (%s)", data->major, data->minor, data->micro, data->distributor' panels/info/cc-info-panel.c || die
	grep -Fq 'DATADIR "/unity/unity-version.xml"' panels/info/cc-info-panel.c || die
	! grep -Fq 'gtk_widget_hide (WID ("version_label"))' panels/info/cc-info-panel.c || die
	sed -i \
		-e "s/UnityLogo.png/GnomeLogoVerticalMedium.svg/" \
		panels/info/info.ui || die
	grep -Fq ">GnomeLogoVerticalMedium.svg<" panels/info/info.ui || die

	# Fix hostname transliteration #
	sed -i \
		-e "/g_convert/,+6 d" \
		-e "s:ASCII \*/:ASCII */\n\tresult = g_str_to_ascii (pretty, NULL);:" \
		panels/info/hostname-helper.c || die
	grep -Fq "translit: '%s'" panels/info/hostname-helper.c || die

	# Rename button to be translated #
	sed -i \
		-e "s/_Add Profile…/Add profile/" \
		panels/network/network-ethernet.ui || die
	grep -Fq 'translatable="yes">Add profile<' panels/network/network-ethernet.ui || die

	# Fix typo (Sha ring) #
	sed -i \
		-e "/Name=/{s/Sha­ring/Sharing/}" \
		panels/sharing/unity-sharing-panel.desktop.in.in || die
	grep -qx "_Name=Sharing" panels/sharing/unity-sharing-panel.desktop.in.in || die

	# Colored Wacom panel icon of gnome-extra/cinnamon-settings-daemon, which #
	#  unity-session pulls in. Yaru has only input-tablet-symbolic, which hides #
	#  the colored input-tablet of its parent themes #
	sed -i \
		-e "s/^Icon=input-tablet$/Icon=csd-wacom/" \
		panels/wacom/unity-wacom-panel.desktop.in.in || die
	grep -qx "Icon=csd-wacom" panels/wacom/unity-wacom-panel.desktop.in.in || die

	# Fix metadata path #
	sed -i \
		-e "/appdatadir/{s/\/appdata/\/metainfo/}" \
		shell/appdata/Makefile.am || die
	grep -Fqx 'appdatadir = $(datadir)/metainfo' shell/appdata/Makefile.am || die

	# Rename cc-remote-login-helper, because gnome-base/gnome-control-center provides it #
	sed -i \
		-e "s/cc-remote-login-helper/ucc-remote-login-helper/g" \
		panels/sharing/{cc-remote-login.c,com.canonical.controlcenter.remote-login-helper.policy.in.in,Makefile.am} || die
	grep -Fq "ucc-remote-login-helper" panels/sharing/cc-remote-login.c || die
	grep -Fq "ucc-remote-login-helper" panels/sharing/com.canonical.controlcenter.remote-login-helper.policy.in.in || die
	sed -i \
		-e "s/cc_remote_login_helper/ucc_remote_login_helper/g" \
		panels/sharing/Makefile.am || die
	mv panels/sharing/cc-remote-login-helper.c panels/sharing/ucc-remote-login-helper.c || die

	# Rename /usr/share/pixmaps/faces/, because gnome-base/gnome-control-center provides it #
	sed -i \
		-e "s/faces/ucc-faces/" \
		panels/user-accounts/data/faces/Makefile.am || die
	grep -Fqx 'imagedir = $(datadir)/pixmaps/ucc-faces' panels/user-accounts/data/faces/Makefile.am || die
	sed -i \
		-e 's/"faces"/"ucc-faces"/' \
		panels/user-accounts/um-photo-dialog.c || die
	grep -Fq '"pixmaps", "ucc-faces"' panels/user-accounts/um-photo-dialog.c || die

	# Add more themes and accent colors #
	sed -i \
		-e 's/\(themes_id\[] = {\)/\1 "Adwaita", "Ambiance", "Radiance", "HighContrast",/' \
		-e 's/\(themes_name\[] = {\)/\1 "Adwaita", "Ambiance", "Radiance", "High Contrast",/' \
		-e 's/\(colors_id\[] = {\)/\1 "Adwaita", "ubuntu-mono-dark", "ubuntu-mono-light", "HighContrast",/' \
		-e 's/\(colors_name\[] = {\)/\1 "Adwaita", "Ambiance", "Radiance", "High Contrast",/' \
		-e '/colors_id/{s/"Yaru-viridian-dark"/"Yaru-viridian-dark", "Yaru-wartybrown", "Yaru-wartybrown-dark", "Yaru-yellow", "Yaru-yellow-dark"/}' \
		-e '/colors_name/{s/"Viridian (Yaru-dark)"/"Viridian (Yaru-dark)", "Warty Brown (Yaru)", "Warty Brown (Yaru-dark)", "Yellow (Yaru)", "Yellow (Yaru-dark)"/}' \
		panels/appearance/cc-appearance-panel.c || die
	grep -Eq 'themes_id\[\] = \{ "Adwaita", "Ambiance", "Radiance", "HighContrast", "Yaru"' \
		panels/appearance/cc-appearance-panel.c || die
	grep -Eq 'themes_name\[\] = \{ "Adwaita", "Ambiance", "Radiance", "High Contrast", "Yaru"' \
		panels/appearance/cc-appearance-panel.c || die
	grep -Eq 'colors_id\[\] = \{ "Adwaita", "ubuntu-mono-dark", .*"Yaru-yellow-dark" \}' \
		panels/appearance/cc-appearance-panel.c || die
	grep -Eq 'colors_name\[\] = \{ "Adwaita", "Ambiance", .*"Yellow \(Yaru-dark\)" \}' \
		panels/appearance/cc-appearance-panel.c || die

	# Disable all language files. They can be incomplete, because Ubuntu's #
	#  language pack packages provide the translations #
	> po/LINGUAS

	ubuntu-versionator_src_prepare
}

src_configure() {
	local mygnome2args=(
		--disable-update-mimedb
		--disable-static
		--enable-documentation
		--disable-fcitx
		--enable-ibus
		$(use_enable bluetooth)
		$(use_enable colord color)
		$(use_enable cups)
		$(use_enable input_devices_wacom wacom)
		$(use_enable kerberos)
		$(use_enable gnome-online-accounts onlineaccounts)
		$(use_with v4l cheese)
	)
	gnome2_src_configure "${mygnome2args[@]}"
}

src_install() {
	gnome2_src_install

	# Remove libgnome-bluetooth.so symlink #
	# as it's provided by net-wireless/gnome-bluetooth #
	rm "${ED}/usr/$(get_libdir)/libgnome-bluetooth.so" 2>/dev/null

	# If a .desktop file does not have inline #
	# translations, fall back to calling gettext #
	local f
	for f in "${ED}"/usr/share/applications/*.desktop; do
		echo "X-GNOME-Gettext-Domain=${PN}" >> "${f}"
	done
}

pkg_postinst() {
	ubuntu-versionator_pkg_postinst

	if use sharing; then
		echo
		elog "USE flag 'sharing' is enabled:"
		elog "To make personal file sharing discoverable on the local network,"
		elog "enable the Avahi daemon:"
		elog "systemctl enable --now avahi-daemon.service"
		echo
	fi

	if use vnc; then
		echo
		ewarn "USE flag 'vnc' is enabled:"
		ewarn "Vino is no longer actively developed or supported."
		ewarn "If you decide to use Vino anyway, you do so at your own risk."
		echo
	fi
}
