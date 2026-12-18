[![GitHub release](https://img.shields.io/github/v/release/jbromain/prestashop-community?sort=semver)](https://github.com/jbromain/prestashop-community/releases)

# PrestaShop Community Edition

An open-source distribution of the PrestaShop e-commerce platform, packaged without the proprietary modules shipped by PrestaShop SA.

## Overview

This repository hosts community builds of PrestaShop, compiled from the upstream source at [github.com/PrestaShop/PrestaShop](https://github.com/PrestaShop/PrestaShop/).

Builds are produced manually whenever a new upstream version is officially released. As a result, releases in this repository may be published with a short delay relative to the upstream project.

**Latest available version:** 9.2.1 (stable)

## What is the PrestaShop Community Edition?

Starting with PrestaShop 9, PrestaShop SA distributes a single official build that bundles the open-source core together with several proprietary modules.

These bundled modules are intended for commercial purposes and are **not required** for the platform to operate. In some cases they introduce additional overhead and may degrade store performance.

The Community Edition published in this repository contains **only** the open-source project and its standard modules — no proprietary components are included.

## Installation

1. Download the desired release archive (`.zip`) from the [Releases](https://github.com/jbromain/prestashop-community/releases) section.
2. Extract the archive and upload its contents to your web server.
3. Open the installation directory in a web browser. The PrestaShop installer will launch and walk you through the setup process.

## Build a release yourself

The `build.sh` script builds a release from the official sources, without waiting for it to be published here. It clones the PrestaShop repository (or updates it), checks out the requested tag and runs the official release tool (`tools/build/CreateRelease.php`).

```bash
./build.sh 9.2.1
```

The archive and its checksum file land in `releases/9.2.1/`. Requirements: git, PHP 8.1+ with the zip extension, Composer, Node 20 (Node 16 for PrestaShop 8), npm, make and zip.

The `--publish` option also creates the matching release on this repository (with [gh](https://cli.github.com/), write access required). The "Build release" GitHub Actions workflow runs every day: it builds and publishes the PrestaShop releases of the last 30 days that are missing here. It can also be run by hand from the Actions tab, for a given tag, with or without publishing.

## Maintainer

This repository is maintained by **Jean-Baptiste Romain**, PrestaShop developer — [realdev.fr](https://www.realdev.fr).
