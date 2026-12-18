[![GitHub release](https://img.shields.io/github/v/release/jbromain/prestashop-community?sort=semver)](https://github.com/jbromain/prestashop-community/releases)

# PrestaShop Community Edition

Distribución de código abierto de la plataforma de comercio electrónico PrestaShop, empaquetada sin los módulos propietarios distribuidos por PrestaShop SA.

## Descripción general

Este repositorio aloja las compilaciones comunitarias de PrestaShop, generadas a partir del código fuente original disponible en [github.com/PrestaShop/PrestaShop](https://github.com/PrestaShop/PrestaShop/).

Las compilaciones se elaboran manualmente cada vez que se publica oficialmente una nueva versión upstream. Por este motivo, las publicaciones de este repositorio pueden aparecer con un breve retraso respecto al proyecto original.

**Última versión disponible:** 9.2.1 (stable)

## ¿Qué es PrestaShop Community Edition?

A partir de PrestaShop 9, PrestaShop SA distribuye una única compilación oficial que agrupa el núcleo de código abierto junto con varios módulos propietarios.

Dichos módulos están orientados a fines comerciales y **no son necesarios** para el funcionamiento de la plataforma. En algunos casos introducen una sobrecarga adicional y pueden degradar el rendimiento de la tienda.

La edición Community publicada en este repositorio contiene **únicamente** el proyecto de código abierto y sus módulos estándar; no se incluye ningún componente propietario.

## Instalación

1. Descargue el archivo de la versión deseada (`.zip`) desde la sección [Releases](https://github.com/jbromain/prestashop-community/releases).
2. Descomprima el archivo y suba su contenido a su servidor web.
3. Acceda al directorio de instalación desde un navegador. El instalador de PrestaShop se iniciará y le guiará durante el proceso de configuración.

## Compilar una versión por tu cuenta

El script `build.sh` compila una versión a partir de las fuentes oficiales, sin esperar a que se publique aquí. Clona el repositorio de PrestaShop (o lo actualiza), se sitúa en la etiqueta solicitada y ejecuta la herramienta oficial de release (`tools/build/CreateRelease.php`).

```bash
./build.sh 9.2.1
```

El archivo y su fichero de checksums se generan en `releases/9.2.1/`. Requisitos: git, PHP 8.1+ con la extensión zip, Composer, Node 20 (Node 16 para PrestaShop 8), npm, make y zip.

La opción `--publish` crea además la release correspondiente en este repositorio (con [gh](https://cli.github.com/), se requieren permisos de escritura). El workflow de GitHub Actions «Build release» se ejecuta cada día: compila y publica las versiones de PrestaShop de los últimos 30 días que faltan aquí. También se puede lanzar a mano desde la pestaña Actions, para una etiqueta concreta, con o sin publicación.

## Mantenedor

Este repositorio está mantenido por **Jean-Baptiste Romain**, desarrollador de PrestaShop — [realdev.fr](https://www.realdev.fr).
