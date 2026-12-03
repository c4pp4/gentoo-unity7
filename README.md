[![Preview of Gentoo Unity⁷ Desktop][preview_image]][preview_image_url]

# Gentoo Unity⁷ Desktop

A Gentoo overlay for building and running the Unity7 desktop environment. It packages the complete desktop from Ubuntu sources, including the Unity shell with Compiz and Nux, Unity Greeter for LightDM, the indicators, lenses and scopes, Unity Control Center and Unity Settings Daemon. The desktop runs on systemd or, experimentally, on OpenRC with elogind.

- [Build instructions][build]
- [USE flag tips][tips]
- [Additional packages list][addp]
- [Source URIs list][uris]
- [Join the Telegram group⬀ (the community home)][tg]
- [G Unity⁷ Desktop for Ubuntu Unity⬀ (a PPA with the patches of this overlay)][ppa]

---

- [Forked from unity-gentoo⬀][fork]
- [About Unity7⬀][wiki]
- [Gentoo Lomiri Desktop⬀ (formerly Unity8)][gld]

---

<sub>The overlay currently supports `amd64` and uses the Gentoo `stable branch` by default. You can build `www-client/firefox` from either the Gentoo stable or testing branch, since global menu support is available for both. The same applies to `mail-client/thunderbird`. Some Unity integration patches are applied to packages from the main Gentoo repository through the ehooks patching system.</sub>

[//]: # (LINKS)
[addp]: docs/additional_packages.md
[build]: docs/build_instructions.md
[fork]: https://github.com/shiznix/unity-gentoo
[gld]: https://gitlab.com/renegart/gentoo-lomiri
[ppa]: https://launchpad.net/~c4pp4/+archive/ubuntu/g-unity7
[preview_image]: https://raw.githubusercontent.com/c4pp4/gentoo-unity7/master/docs/assets/preview.png "Preview of Gentoo Unity⁷ Desktop"
[preview_image_url]: https://github.com/c4pp4/gentoo-unity7/blob/master/docs/assets/preview.png
[tg]: https://t.me/gentoo_unity7_lomiri
[tips]: docs/use_flag_tips.md
[uris]: docs/source_uris.md
[wiki]: https://en.wikipedia.org/wiki/Unity_(user_interface)
