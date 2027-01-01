<p align="center">
  <img src="cover.png" width="240" alt="Jaquette de Dragon Quest Monsters Joker">
</p>

<h1 align="center">playdqmj1-overlay</h1>

<p align="center">
  <a href="../README.md">English</a> · <b>Français</b> · <a href="README.ja.md">日本語</a>
</p>

<p align="center">
  L'overlay Gentoo du client PlayDQMJ1.
</p>

<p align="center">
  Fonctionne : ouvrir votre ROM, voir les modèles, écouter la musique, changer les réglages.<br>
  Pas encore : combats, exploration, sauvegardes.<br>
  Prévu : combats, jeu en solo, matchs en ligne, rediffusions.
</p>

<p align="center">
  <a href="https://packages.dqmj1.wiki/fr/"><b>packages.dqmj1.wiki</b></a> ·
  <a href="https://play.dqmj1.wiki/fr/"><b>Ouvrir la visionneuse</b></a> ·
  <a href="https://security.dqmj1.wiki/fr/">Sécurité</a>
</p>

<p align="center">
  <a href="https://codeberg.org/FantasmaGlad/playdqmj1-overlay"><picture><source media="(prefers-color-scheme: dark)" srcset="icons/codeberg-white.svg"><img src="icons/codeberg.svg" width="16" height="16" valign="middle" alt="Codeberg"></picture></a>&nbsp;Copie de secours :&nbsp;<a href="https://codeberg.org/FantasmaGlad/playdqmj1-overlay">codeberg.org/FantasmaGlad/playdqmj1-overlay</a>
</p>

<p align="center">
  <a href="https://github.com/FantasmaGlad/playdqmj1-overlay/actions/workflows/ci.yml"><img src="https://github.com/FantasmaGlad/playdqmj1-overlay/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="../LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue" alt="Licence : MIT"></a>
</p>

## Installer

<img src="icons/gentoo.svg" width="20" height="20" valign="middle" alt="Gentoo">&nbsp;**Gentoo**, amd64 et arm64. La première commande demande `app-eselect/eselect-repository`.

```bash
url=https://github.com/FantasmaGlad/playdqmj1-overlay
eselect repository add playdqmj1 git $url
emaint sync --repo playdqmj1
keywords=/etc/portage/package.accept_keywords
echo games-rpg/playdqmj1-bin >> $keywords/playdqmj1
emerge --ask games-rpg/playdqmj1-bin
```

Après `emaint sync --repo playdqmj1`, `emerge --ask --update games-rpg/playdqmj1-bin` met le client à jour. `emerge --ask --depclean games-rpg/playdqmj1-bin` le retire. L'overlay garde les trois dernières versions.

## Contribuer

Lisez d'abord le [guide de contribution](CONTRIBUTING.md) et le [code de conduite](CODE_OF_CONDUCT.md), en anglais.

## Autres dépôts

| Dépôt | Contenu |
| :--- | :--- |
| [playdqmj1-client](https://github.com/FantasmaGlad/playdqmj1-client) | Le client, pour ordinateur et navigateur |
| [playdqmj1-web](https://github.com/FantasmaGlad/playdqmj1-web) | [play.dqmj1.wiki](https://play.dqmj1.wiki/fr/) |
| [playdqmj1-server](https://github.com/FantasmaGlad/playdqmj1-server) | Serveur PvP et API publique |
| [playdqmj1-core](https://github.com/FantasmaGlad/playdqmj1-core) | Formats, combats et protocole |
| [playdqmj1-reverse](https://github.com/FantasmaGlad/playdqmj1-reverse) | Outils pour la ROM et vérification |
| [playdqmj1-decomp](https://github.com/FantasmaGlad/playdqmj1-decomp) | [reverse.dqmj1.wiki](https://reverse.dqmj1.wiki/fr/) |
| [playdqmj1-music](https://github.com/FantasmaGlad/playdqmj1-music) | [music.dqmj1.wiki](https://music.dqmj1.wiki/fr/) |
| [playdqmj1-packages](https://github.com/FantasmaGlad/playdqmj1-packages) | [packages.dqmj1.wiki](https://packages.dqmj1.wiki/fr/) |
| [playdqmj1-security](https://github.com/FantasmaGlad/playdqmj1-security) | Signalement des failles et clés des versions |
| [playdqmj1-wiki](https://github.com/FantasmaGlad/playdqmj1-wiki) | [dqmj1.wiki](https://dqmj1.wiki/fr/) |

## Licence

MIT : [LICENSE](../LICENSE). Elle ne couvre ni la jaquette, ni le jeu Dragon Quest Monsters Joker. Tous les droits sur les deux, et sur la musique, appartiennent à ARMOR PROJECT, BIRD STUDIO, SQUARE ENIX et SUGIYAMA KOBO. PlayDQMJ1 est un projet de fans non officiel, sans lien avec SQUARE ENIX. Les logos appartiennent à leurs propriétaires.
