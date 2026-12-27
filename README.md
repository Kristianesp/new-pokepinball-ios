<div align="center">

<img src="assets/logo/full-logo.png" width="400" alt="New Poké Pinball Ruby and Sapphire">

# New Poké Pinball for iPhone, iPad and Mac

**An unofficial iOS and macOS port of [New Poké Pinball Ruby and Sapphire](https://github.com/ZallaxDev/new-pokepinball), by [ZallaxDev](https://github.com/ZallaxDev)**

[English](#english) · [Español](#español)

</div>

---

## English

> [!NOTE]
> **iPhone, iPad and Mac are now in the original project.** Since version 2.0.2 its author publishes the IPA and
> the DMG, with the online ranking: **[download them there](https://github.com/ZallaxDev/new-pokepinball/releases/latest)**.
> The ones here are from before (2.0.1) and will not be updated.
>
> - **iPhone:** the official one needs iOS 17 or later, and installs as a separate app. To take your saves with you,
>   copy the files of the old app's folder to the new one's in Files > On My iPhone, before removing the old app
>   (not tried).
> - **Mac:** the official one uses the same data folder, so your saves should still be there.

The game, its 3D tables, art, menus and music are the work of **ZallaxDev and contributors**. This repository
only adds what an iPhone and a Mac need, and one change to the shop. For Windows, Linux, Android and Nintendo
Switch, for news and to support its author, go to the [original project](https://github.com/ZallaxDev/new-pokepinball).
Its README is kept here as [README.upstream.md](README.upstream.md).

> [!IMPORTANT]
> **You need your own copy of the game.** There is no ROM here, nor in the app: it asks for yours on its first
> run. This is a fan project, with no relation to Nintendo, The Pokémon Company or the original project's author.

### Downloads

From the [releases](https://github.com/Kristianesp/new-pokepinball-ios/releases):

- **[iPhone](https://github.com/Kristianesp/new-pokepinball-ios/releases/tag/ios-1):** an unsigned IPA, to install with
  Sideloadly, AltStore or the like ([how](ios_port/README.md)).
- **[Mac, beta](https://github.com/Kristianesp/new-pokepinball-ios/releases/tag/macos-beta1):** a DMG for Apple Silicon, not
  notarized. Tried briefly on a Mac mini M6 with macOS 27.0.1.

Neither updates itself. On its first run the game downloads its 3D models from the original project's author.

### What this port adds

Based on version 2.0.1 ([34e61f6](https://github.com/ZallaxDev/new-pokepinball/commit/34e61f6)):

- the renderer on OpenGL ES 3.0, the newest version Apple has;
- the game's data and code linked as an iOS program (Apple's linker lacks what the other builds use);
- the system's file picker, haptics, HTTPS downloads and the notch or Dynamic Island's space;
- a build that needs no Mac of your own: [GitHub Actions](.github/workflows/ios.yml) makes the IPA and the DMG;
- the shop and the choice of evolution on the cabinet's own screen, by [AvgBlue](https://github.com/AvgBlue), from the
  original project's [pull request #6](https://github.com/ZallaxDev/new-pokepinball/pull/6).

The game's rules and physics are untouched. What the ports need is in [`ios_port/`](ios_port/README.md) and
[`macos_port/`](macos_port/README.md), or behind `NX_IOS`, `NX_PHONE`, `NX_GLES30`, `NX_MACOS` and `NX_GL41` in
`switch_port/`.

### State

- Played on an iPhone 18 Pro with iOS 27.2. It is built for iOS 14 or later, but other iPhones, iPads and
  versions of iOS have not been tried.
- It must be built with Xcode 26 or earlier: SDL2 does not have the scene life cycle that the iOS 27 SDK requires.
- To build it yourself, see [`ios_port/README.md`](ios_port/README.md).

There is another iOS port, proposed to the original project in
[its pull request #4](https://github.com/ZallaxDev/new-pokepinball/pull/4), with its own Xcode project.

### Mac

There is also a native version for Apple Silicon Macs (arm64, macOS 11 or later): the desktop game, with a window,
the keyboard and controllers, on OpenGL 4.1, in a DMG that is not notarized. It was
tried briefly, and worked, on a Mac mini M6 with macOS 27.0.1; other Macs have not been tried. See
[`macos_port/README.md`](macos_port/README.md).

### Licence and credits

*New Poké Pinball Ruby and Sapphire by Zallax and contributors*,
<https://github.com/ZallaxDev/new-pokepinball>. This port, a modified version, is under the same licence,
[CC BY-NC-SA 4.0](LICENSE-PORT.md): credit, no commercial use, share alike. What that licence does not cover
(the original game, the [pret/pokepinballrs](https://github.com/pret/pokepinballrs) decompilation, the 3D
models, libraries) is in [NOTICE.md](NOTICE.md), [MODELS.md](MODELS.md) and [PROVENANCE.md](PROVENANCE.md).

The iOS and macOS ports were written with AI (Anthropic's Claude). The original project's use of AI is in
[AI_DISCLOSURE.md](AI_DISCLOSURE.md).

---

## Español

> [!NOTE]
> **El juego para iPhone, iPad y Mac ya está en el proyecto original.** Desde la versión 2.0.2, su autor publica el IPA
> y el DMG, con el ranking online: **[descárgalos allí](https://github.com/ZallaxDev/new-pokepinball/releases/latest)**.
> Los de aquí son anteriores (2.0.1) y no se van a actualizar.
>
> - **iPhone:** el oficial necesita iOS 17 o posterior y se instala como otra app. Para llevarte la partida, copia los
>   archivos de la carpeta de la app vieja a la de la nueva en Archivos > En mi iPhone, antes de borrar la vieja
>   (sin probar).
> - **Mac:** el oficial usa la misma carpeta de datos, así que la partida debería seguir ahí.

Port **no oficial** para iPhone, iPad y Mac de
[New Poké Pinball Ruby and Sapphire](https://github.com/ZallaxDev/new-pokepinball). El juego, las mesas en 3D, el
arte, los menús y la música son obra de **ZallaxDev y colaboradores**; aquí solo se añade lo que necesitan un
iPhone y un Mac, y un cambio en la tienda. Para las demás plataformas y para apoyar a su autor, visita el proyecto original.

> [!IMPORTANT]
> **Necesitas tu propia copia del juego.** Aquí no hay ninguna ROM, ni tampoco en la app: te pide la tuya la
> primera vez. Es un proyecto de fans, sin relación con Nintendo, The Pokémon Company ni el autor del original.

**Descargas**, en [Releases](https://github.com/Kristianesp/new-pokepinball-ios/releases):

- **[iPhone](https://github.com/Kristianesp/new-pokepinball-ios/releases/tag/ios-1):** un IPA sin firmar, para instalar con
  Sideloadly, AltStore o similar ([cómo](ios_port/README.md)).
- **[Mac, beta](https://github.com/Kristianesp/new-pokepinball-ios/releases/tag/macos-beta1):** un DMG para Apple Silicon
  (macOS 11 o posterior), sin notarizar. Probado brevemente en un Mac mini M6 con macOS 27.0.1.

Ninguna se actualiza sola. La primera vez, el juego descarga los modelos 3D del autor del original.

**Más detalles**

- **Tienda y elección de evolución en la pantalla de la propia máquina**, de [AvgBlue](https://github.com/AvgBlue), del
  [pull request #6](https://github.com/ZallaxDev/new-pokepinball/pull/6) del proyecto original.
- **Probado** en un iPhone 18 Pro con iOS 27.2. Está compilado para iOS 14 o posterior, pero no se ha probado en
  otros iPhone, en iPad ni en otras versiones.
- **Compilar** no exige tener un Mac: [GitHub Actions](.github/workflows/ios.yml) genera el IPA y el DMG.
  Hace falta Xcode 26 o anterior. Los pasos, y cómo instalarlo con Sideloadly o AltStore, están en
  [`ios_port/README.md`](ios_port/README.md).
- Hay otro port para iOS, propuesto al proyecto original en su
  [pull request #4](https://github.com/ZallaxDev/new-pokepinball/pull/4).
- **En Mac** es el juego de escritorio, con ventana, teclado y mandos: [`macos_port/README.md`](macos_port/README.md).

**Licencia:** la misma del original, [CC BY-NC-SA 4.0](LICENSE-PORT.md): citar al autor, sin uso comercial y
compartir igual. Los ports para iOS y macOS se han escrito con IA (Claude, de Anthropic).
