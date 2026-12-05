<img width="2172" height="724" alt="Unreal Android" src="images/unreal-header.jpg" />

# Unreal Android 7 – NVIDIA SHIELD Tablet edition

A fork of [Andiweli/Unreal-Android](https://github.com/Andiweli/Unreal-Android), the Android port of Unreal (1998, Unreal Engine 1). This repository makes it run well on the **NVIDIA SHIELD Tablet / Tablet K1 on Android 7.0** with the **SHIELD Controller**, and fixes several problems that also affect the regular Android build.

> [!NOTE]
> Unofficial fan port. No game data is included: you need your own legally obtained Unreal v200 files.
> Unreal, Unreal Engine and related trademarks are owned by Epic Games. This project is not affiliated with or endorsed by Epic Games.

---

## What this repository adds

- **A dedicated Tegra K1 build.** The `shieldK1` APK is compiled for the SHIELD Tablet's Cortex-A15 CPU (`-mcpu=cortex-a15 -mfpu=neon-vfpv4`), which gives the engine hardware integer divide and fused multiply-add. CI checks every build for those instructions. The APK refuses to start on other processors.
- **SHIELD Controller support.** Back works like Select (Translator in game, back in menus), and the controller's volume slider and NVIDIA button keep their system functions while playing.
- **Master Volume** in the AUDIO/VIDEO menu.
- **Fixes for imported Windows game folders.** A Windows `Unreal.ini`/`Default.ini` used to stop the game with "Can't find file for package 'Galaxy'" and could save a master volume of 0, muting all sound. Both are now repaired automatically.
- **Fixes for older and 32-bit Android.** A startup crash on 32-bit devices running Android 4.3 or newer, and the status bar staying visible over the game.
- **Signed releases that update in place.** CI signs every APK with this repository's key and gives each build a higher version number, so new builds install over old ones.

## Which APK to install

Download from [Releases](https://github.com/dleer/Unreal-Android7/releases).

| APK | For |
|---|---|
| `Unreal-<version>-TegraK1-….apk` | NVIDIA SHIELD Tablet / Tablet K1 (Tegra K1), Android 7.0 |
| `Unreal-<version>-Android.apk` | Every other Android device (32- and 64-bit ARM, Android 4.1 or newer) |

Both install as `com.ast.unreal`, so install only one. Development builds of the Tegra K1 APK are also attached to every CI run as the `Unreal-TegraK1-apk` artifact.

> [!IMPORTANT]
> A copy signed with a different key (an upstream release or a local debug build) has to be uninstalled once before installing these APKs. Uninstalling deletes `Android/data/com.ast.unreal`, including the imported game files, so keep your game ZIP or a copy of the `Unreal` folder.

## Installing the game data

1. Copy your Unreal v200 game folder, or a ZIP of it, to the device (for example to Downloads).
2. Start the game. On first start it asks for the folder or ZIP and imports it into the app's data folder. This takes a while.
3. The game starts when the import is done.

The game folder needs at least:

```text
Unreal/
├── System/
├── Maps/
├── Textures/
├── Sounds/
└── Music/
```

A Windows install folder works as it is: Windows-only drivers in its configuration are switched to the Android ones on start.

## Controls

The game is designed for a controller; touch controls (RetroTouch) are available when no controller is connected.

| SHIELD Controller | Action |
|---|---|
| Start | Open / close the menu |
| Back | Translator in game, back in menus |
| Left stick / right stick | Move / look |
| L3 + A | Toggle infinite ammo |
| L3 + Y | Toggle infinite health |
| Volume slider, NVIDIA button | System volume and voice search |

Other buttons follow the bindings in OPTIONS > Customize Controls. If turning or moving feels slow, adjust it there.

---

## Building

Builds run on GitHub Actions ([`.github/workflows/shield-k1.yml`](.github/workflows/shield-k1.yml)):

- Every push to `main` or a `shield-*` branch, and every pull request, builds the signed Tegra K1 APK, verifies its signature and version, and checks `libUnreal.so` for the K1 instructions.
- A version tag (`v2.3.2`, matching `androidVersionName`) also builds the regular Android APK and publishes both as a GitHub Release, with notes from `docs/releases/<tag>.md`.
- Signing uses the repository secrets `ANDROID_KEYSTORE_BASE64` and `ANDROID_KEYSTORE_PASSWORD` (optional: `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`).

To build locally you need JDK 17, Android SDK 36, NDK `23.2.8568313`, CMake `3.22.1` and Gradle 8.13 (the repository has no `gradle-wrapper.jar`; Android Studio works too). Set `sdk.dir` in `source/local.properties`, then from `source/`:

```text
gradle :app:assembleShieldK1Release   # Tegra K1 APK
gradle :app:assembleNormalRelease     # regular Android APK
```

The build downloads the UE1, SDL2 and OpenAL Soft sources and applies this project's patches. Local builds are signed with the Android Studio debug key unless `ANDROID_KEYSTORE_FILE` and the password variables are set.

## Repository layout

| Path | Contents |
|---|---|
| `source/` | The Android app: Gradle build, Java launcher and SDL activity, native patch overlays for UE1 and SDL2 |
| `AGENTS.md`, `docs/k1-reference.md` | Tegra K1 / Android 7.0 performance guidelines and measured device data, for contributors and review agents |
| `tools/k1_lint.py` | Static checks for code that is slow or unsupported on the Tegra K1 |
| `docs/releases/` | Release notes |

## Credits

Based on [Unreal-Android](https://github.com/Andiweli/Unreal-Android) by Andiweli, which builds on the [UE1](https://github.com/fgsfdsfgs/UE1) source port by fgsfdsfgs, [SDL2](https://www.libsdl.org/) and [OpenAL Soft](https://github.com/kcat/openal-soft). See `source/THIRDPARTY.md`.

## Legal

Unreal, Unreal Engine and related names, assets and trademarks are property of Epic Games. Portions of the materials used are trademarks and/or copyrighted works of Epic Games, Inc. This repository does **not** include commercial game data; you must own a legal copy of Unreal to use this port. This material is not official and is not endorsed by Epic Games. Do not use this project for commercial purposes.
