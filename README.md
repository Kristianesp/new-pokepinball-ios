<div align="center">

<img src="assets/logo/full-logo.png" width="400" alt="New Poké Pinball Ruby and Sapphire">

# New Poké Pinball for iPhone and iPad

**An unofficial iOS port of [New Poké Pinball Ruby and Sapphire](https://github.com/ZallaxDev/new-pokepinball), by [ZallaxDev](https://github.com/ZallaxDev)**

[English](#english) · [Español](#español)

</div>

---

## English

The game, its 3D tables, art, menus and music are the work of **ZallaxDev and contributors**. This repository
only adds what an iPhone needs. For Windows, Linux, Android and Nintendo Switch, for news and to
support its author, go to the [original project](https://github.com/ZallaxDev/new-pokepinball).
Its README is kept here as [README.upstream.md](README.upstream.md).

> [!IMPORTANT]
> **You need your own copy of the game.** There is no ROM here, nor in the app: it asks for yours on its first
> run. This is a fan project, with no relation to Nintendo, The Pokémon Company or the original project's author.

### What this port adds

Based on version 2.0.1 ([34e61f6](https://github.com/ZallaxDev/new-pokepinball/commit/34e61f6)):

- the renderer on OpenGL ES 3.0, the newest version Apple has;
- the game's data and code linked as an iOS program (Apple's linker lacks what the other builds use);
- the system's file picker, haptics, HTTPS downloads and the notch or Dynamic Island's space;
- a build that needs no Mac of your own: [GitHub Actions](.github/workflows/ios.yml) makes an unsigned IPA.

The game's rules and physics are untouched. Everything new is in [`ios_port/`](ios_port/README.md) or behind
`NX_IOS`, `NX_PHONE` and `NX_GLES30` in `switch_port/`.

### State

- Played on an iPhone 18 Pro with iOS 27.2. It is built for iOS 14 or later, but other iPhones, iPads and
  versions of iOS have not been tried.
- It must be built with Xcode 26 or earlier: SDL2 does not have the scene life cycle that the iOS 27 SDK requires.
- It does not update itself.

There is no IPA to download here for now. To build one, see [`ios_port/README.md`](ios_port/README.md), which also
says how to install it with Sideloadly or AltStore.

There is another iOS port, proposed to the original project in
[its pull request #4](https://github.com/ZallaxDev/new-pokepinball/pull/4), with its own Xcode project.

### Mac

There is also a native version for Apple Silicon Macs (arm64, macOS 11 or later): the desktop game, with a window,
the keyboard and controllers, on OpenGL 4.1, in a DMG that is not notarized. **Not yet tried by a person on a Mac.**
There is no DMG to download here for now, and it does not update itself. See
[`macos_port/README.md`](macos_port/README.md).

### Licence and credits

*New Poké Pinball Ruby and Sapphire by Zallax and contributors*,
<https://github.com/ZallaxDev/new-pokepinball>. This port, a modified version, is under the same licence,
[CC BY-NC-SA 4.0](LICENSE-PORT.md): credit, no commercial use, share alike. What that licence does not cover
(the original game, the [pret/pokepinballrs](https://github.com/pret/pokepinballrs) decompilation, the 3D
models, libraries) is in [NOTICE.md](NOTICE.md), [MODELS.md](MODELS.md) and [PROVENANCE.md](PROVENANCE.md).

The iOS port was written with AI (Anthropic's Claude). The original project's use of AI is in
[AI_DISCLOSURE.md](AI_DISCLOSURE.md).

---

## Español

Port **no oficial** para iPhone y iPad de
[New Poké Pinball Ruby and Sapphire](https://github.com/ZallaxDev/new-pokepinball). El juego, las mesas en 3D, el
arte, los menús y la música son obra de **ZallaxDev y colaboradores**; aquí solo se añade lo que necesita un
iPhone. Para las demás plataformas y para apoyar a su autor, visita el proyecto original.

> [!IMPORTANT]
> **Necesitas tu propia copia del juego.** Aquí no hay ninguna ROM, ni tampoco en la app: te pide la tuya la
> primera vez. Es un proyecto de fans, sin relación con Nintendo, The Pokémon Company ni el autor del original.

- **Probado** en un iPhone 18 Pro con iOS 27.2. Está compilado para iOS 14 o posterior, pero no se ha probado en
  otros iPhone, en iPad ni en otras versiones.
- **Compilar** no exige tener un Mac: [GitHub Actions](.github/workflows/ios.yml) genera un IPA sin firmar.
  Hace falta Xcode 26 o anterior. Los pasos, y cómo instalarlo con Sideloadly o AltStore, están en
  [`ios_port/README.md`](ios_port/README.md).
- **Todavía no hay un IPA para descargar** aquí, y la app no se actualiza sola.
- Hay otro port para iOS, propuesto al proyecto original en su
  [pull request #4](https://github.com/ZallaxDev/new-pokepinball/pull/4).
- **Versión para Mac** (Apple Silicon, macOS 11 o posterior): el juego de escritorio, con ventana, teclado y mandos,
  en un DMG sin notarizar. **Todavía no la ha probado una persona en un Mac.** No hay DMG para descargar aquí ni se
  actualiza sola; los pasos están en [`macos_port/README.md`](macos_port/README.md).

**Licencia:** la misma del original, [CC BY-NC-SA 4.0](LICENSE-PORT.md): citar al autor, sin uso comercial y
compartir igual. El port para iOS se ha escrito con IA (Claude, de Anthropic).
