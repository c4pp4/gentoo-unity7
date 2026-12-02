# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

UVER=+21.10.20210613.1
UREV=0ubuntu5

inherit desktop gnome2 cmake ubuntu-versionator

DESCRIPTION="Session management, status and user switching indicator for Unity7"
HOMEPAGE="https://launchpad.net/indicator-session"
SRC_URI="${SRC_URI} $(uuri "${UFILE}-${UREV}.diff.gz")"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="amd64"
IUSE="+help systemd"
RESTRICT="test"

COMMON_DEPEND="
	>=dev-libs/glib-2.43.2:2

	systemd? ( sys-apps/systemd[pam] )
	!systemd? ( sys-auth/elogind[pam] )
"
RDEPEND="${COMMON_DEPEND}
	dev-libs/libindicator:3
	gnome-base/dconf
	gnome-base/gnome-settings-daemon
	gnome-base/gsettings-desktop-schemas

	help? (
		gnome-extra/yelp
		gnome-extra/gnome-user-docs
		unity-base/ubuntu-docs
	)
"
DEPEND="${COMMON_DEPEND}
	sys-apps/dbus
	unity-base/unity-settings-daemon
"
BDEPEND="
	>=dev-build/cmake-extras-1.3
	dev-util/intltool
	virtual/pkgconfig
"

PATCHES=(
	# Look up the session when XDG_SESSION_ID is not set. Debian and Ubuntu #
	#  do not pass XDG_SEAT, XDG_SEAT_PATH and XDG_SESSION_ID to systemd --user, #
	#  which starts the service. cinnamon-session removes XDG_SEAT and #
	#  XDG_SESSION_ID from systemd --user when it starts, so a service started #
	#  later in the session does not get them either #
	"${FILESDIR}"/look-up-display-session.patch
)

src_unpack() {
	ubuntu-versionator_src_unpack
}

src_prepare() {
	# Fix build with CMake 4 #
	sed -i "/cmake_minimum_required/{s/2\.8\.9/3.10/}" CMakeLists.txt || die

	if use help; then
		sed -i \
			-e 's:distro_name = g_strdup(value):distro_name = g_strdup(\"Unity\"):g' \
			src/service.c || die
		grep -Fq 'distro_name = g_strdup("Unity")' src/service.c || die
		sed -i \
			-e 's:run_outside_app ("yelp");:run_outside_app ("yelp help\:ubuntu-help");:' \
			src/backend-dbus/actions.c || die
		grep -Fq 'run_outside_app ("yelp help:ubuntu-help");' src/backend-dbus/actions.c || die
	else
		sed -i \
			-e '/"indicator.help");$/{s|^|//|}' \
			src/service.c || die
		grep -q '^//.*"indicator.help");$' src/service.c || die
	fi

	# Fix build attempting to violate sandbox #
	sed -i '/gtk-update-icon-cache/,+1 d' data/icons/CMakeLists.txt || die

	# Remove dependency on whoopsie (Ubuntu's error submission tracker) #
	sed -i 's:libwhoopsie):):g' CMakeLists.txt || die
	sed -i '/whoopsie/d' src/service.c || die

	# Disable all language files. They can be incomplete, because Ubuntu's #
	#  language pack packages provide the translations #
	cmake_comment_add_subdirectory po

	ubuntu-versionator_src_prepare
}

src_install() {
	cmake_src_install

	use help && domenu "${FILESDIR}/unity-yelp.desktop"

	# Indicator service D-Bus activation (delegated to systemd if running) #
	insinto /usr/share/dbus-1/services
	doins "${FILESDIR}"/com.canonical.indicator.session.service
}
