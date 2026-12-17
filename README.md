[![GitHub release](https://img.shields.io/github/v/release/jbromain/prestashop-community?sort=semver)](https://github.com/jbromain/prestashop-community/releases)

(English below)

# Version communautaire de PrestaShop
Solution e-commerce open source PrestaShop, version communautaire sans les modules Prestashop SA.

Ce dépôt stocke les versions communautaires de PrestaShop, c'est-à-dire les distributions construites à partir du projet https://github.com/PrestaShop/PrestaShop/

De ce fait les distributions ne contiennent pas les modules distribués par PrestaShop SA.

Les distributions sont construites manuellement par mes soins lorsqu'une nouvelle version est officiellement disponible, parfois avec un délai de quelques jours.

Dernières versions disponibles: 9.2.1 (stable)

## Qu'est-ce que la version communautaire de PrestaShop ?

A partir de Prestashop 9, la société PrestaShop SA distribue une seule version de PrestaShop: elle inclut le projet Open Source, bien sûr, mais aussi plusieurs modules propriétaires.

Ces modules sont conçus dans un but commercial et ne sont pas nécessaires au fonctionnement du logiciel PrestaShop. Ils sont parfois lourds et peuvent ralentir inutilement la boutique.

Cette version communautaire contient SEULEMENT le projet Open Source, incluant les modules classiques.

## Comment utiliser ce dépôt ?
- Téléchargez la version souhaitée (ZIP) à droite, sous Releases
- Décompressez l'archive et placez son contenu sur votre serveur web
- Naviguez à cet emplacement via votre navigateur; l'installeur PrestaShop va démarrer et vous guider pour effectuer l'installation.

## Construire une version soi-même

Le script `build.sh` construit une version à partir des sources officielles, sans attendre sa publication ici. Il clone le dépôt PrestaShop (ou le met à jour), se place sur le tag demandé et lance l'outil de release officiel (`tools/build/CreateRelease.php`).

```bash
./build.sh 9.2.1
```

L'archive et son fichier de checksums arrivent dans `releases/9.2.1/`. Prérequis : git, PHP 8.1+ avec l'extension zip, Composer, Node 20 (Node 16 pour PrestaShop 8), npm, make et zip.

L'option `--publish` crée en plus la release correspondante sur ce dépôt (avec [gh](https://cli.github.com/), droits d'écriture requis). Le workflow GitHub Actions « Build release » tourne chaque jour : il construit et publie automatiquement les versions PrestaShop sorties ces 30 derniers jours qui manquent ici. On peut aussi le lancer à la main depuis l'onglet Actions, pour un tag donné, avec ou sans publication.

Ce dépôt est géré et maintenu par Jean-Baptiste Romain, développeur PrestaShop: https://www.realdev.fr



# PrestaShop Community version
PrestaShop open source e-commerce solution, community version without Prestashop SA modules

This repository stores community versions of PrestaShop, i.e., distributions built from the project https://github.com/PrestaShop/PrestaShop/

The builds therefore do not contain the modules distributed by PrestaShop SA.

The builds are manually created by me when a new version is officially released, so there may be a few days' delay.

Last available versions: 9.2.1 (stable)

## What is the PrestaShop community version?

Since version 9, PrestaShop SA (the company) distributes a single version of PrestaShop: this includes the Open Source project, of course, but also many proprietary modules.

These modules are intended for commercial purposes and are not required for the PrestaShop software to function. They are sometimes heavy and can slow down the store unnecessarily.

This community version contains ONLY the Open Source project, including the classic modules.

## How to use this repository?
- Download the desired version (ZIP) on the right, under Releases
- Unzip the file and place its content on your web server
- Navigate to this location from your browser; the PrestaShop installer will start and guide you through the installation.

## Build a release yourself

The `build.sh` script builds a release from the official sources, without waiting for it to be published here. It clones the PrestaShop repository (or updates it), checks out the requested tag and runs the official release tool (`tools/build/CreateRelease.php`).

```bash
./build.sh 9.2.1
```

The archive and its checksum file land in `releases/9.2.1/`. Requirements: git, PHP 8.1+ with the zip extension, Composer, Node 20 (Node 16 for PrestaShop 8), npm, make and zip.

The `--publish` option also creates the matching release on this repository (with [gh](https://cli.github.com/), write access required). The "Build release" GitHub Actions workflow runs every day: it builds and publishes the PrestaShop releases of the last 30 days that are missing here. It can also be run by hand from the Actions tab, for a given tag, with or without publishing.

This repository is managed and maintained by Jean-Baptiste Romain, PrestaShop developer: https://www.realdev.fr
