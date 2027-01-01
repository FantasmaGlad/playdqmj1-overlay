<p align="center">
  <img src="docs/cover.png" width="240" alt="Cover art of Dragon Quest Monsters Joker">
</p>

<h1 align="center">playdqmj1-overlay</h1>

<p align="center">
  <b>English</b> · <a href="docs/README.fr.md">Français</a> · <a href="docs/README.ja.md">日本語</a>
</p>

<p align="center">
  The Gentoo overlay of the PlayDQMJ1 client.
</p>

<p align="center">
  Works: opening your ROM, viewing its models, playing its music, changing the settings.<br>
  Not yet: battles, exploration, saves.<br>
  Planned: battles, the solo game, online matches, replays.
</p>

<p align="center">
  <a href="https://packages.dqmj1.wiki"><b>packages.dqmj1.wiki</b></a> ·
  <a href="https://play.dqmj1.wiki"><b>Open the viewer</b></a> ·
  <a href="docs/SECURITY.md">Security</a>
</p>

<p align="center">
  <a href="https://codeberg.org/FantasmaGlad/playdqmj1-overlay"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/icons/codeberg-white.svg"><img src="docs/icons/codeberg.svg" width="16" height="16" valign="middle" alt="Codeberg"></picture></a>&nbsp;Backup copy:&nbsp;<a href="https://codeberg.org/FantasmaGlad/playdqmj1-overlay">codeberg.org/FantasmaGlad/playdqmj1-overlay</a>
</p>

<p align="center">
  <a href="https://github.com/FantasmaGlad/playdqmj1-overlay/actions/workflows/ci.yml"><img src="https://github.com/FantasmaGlad/playdqmj1-overlay/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue" alt="License: MIT"></a>
</p>

## Install

<img src="docs/icons/gentoo.svg" width="20" height="20" valign="middle" alt="Gentoo">&nbsp;**Gentoo**, amd64 and arm64. The first command needs `app-eselect/eselect-repository`.

```bash
url=https://github.com/FantasmaGlad/playdqmj1-overlay
eselect repository add playdqmj1 git $url
emaint sync --repo playdqmj1
keywords=/etc/portage/package.accept_keywords
echo games-rpg/playdqmj1-bin >> $keywords/playdqmj1
emerge --ask games-rpg/playdqmj1-bin
```

After `emaint sync --repo playdqmj1`, `emerge --ask --update games-rpg/playdqmj1-bin` updates the client. `emerge --ask --depclean games-rpg/playdqmj1-bin` removes it. The overlay keeps the three latest versions.

## Contributing

Read the [contributing guide](docs/CONTRIBUTING.md) and the [code of conduct](docs/CODE_OF_CONDUCT.md) first.

## Related

| Repository | Content |
| :--- | :--- |
| [playdqmj1-client](https://github.com/FantasmaGlad/playdqmj1-client) | The client, for desktop and browser |
| [playdqmj1-web](https://github.com/FantasmaGlad/playdqmj1-web) | [play.dqmj1.wiki](https://play.dqmj1.wiki) |
| [playdqmj1-server](https://github.com/FantasmaGlad/playdqmj1-server) | PvP server and public API |
| [playdqmj1-core](https://github.com/FantasmaGlad/playdqmj1-core) | Formats, battles and protocol |
| [playdqmj1-reverse](https://github.com/FantasmaGlad/playdqmj1-reverse) | ROM tools and verification |
| [playdqmj1-decomp](https://github.com/FantasmaGlad/playdqmj1-decomp) | [reverse.dqmj1.wiki](https://reverse.dqmj1.wiki) |
| [playdqmj1-music](https://github.com/FantasmaGlad/playdqmj1-music) | [music.dqmj1.wiki](https://music.dqmj1.wiki) |
| [playdqmj1-packages](https://github.com/FantasmaGlad/playdqmj1-packages) | [packages.dqmj1.wiki](https://packages.dqmj1.wiki) |
| [playdqmj1-security](https://github.com/FantasmaGlad/playdqmj1-security) | Vulnerability reports and release keys |
| [playdqmj1-wiki](https://github.com/FantasmaGlad/playdqmj1-wiki) | [dqmj1.wiki](https://dqmj1.wiki) |

## License

MIT: [LICENSE](LICENSE). It covers neither the cover art nor the game Dragon Quest Monsters Joker. All rights to both, and to the music, belong to ARMOR PROJECT, BIRD STUDIO, SQUARE ENIX and SUGIYAMA KOBO. PlayDQMJ1 is an unofficial fan project, not affiliated with SQUARE ENIX. The logos belong to their owners.
