# Building Spider-Man 2 Quest VR

The Quest app is DolphinXR's Android build (the `quest` flavor) with Spider-Man 2's data in `Data/Sys`. The PC build
is used only as a test rig (the Agent Server, memory research, the VR patches' logic); the release is the APK.

## What you need (Windows)

| Tool | Version | Notes |
|---|---|---|
| JDK | 17 | `JAVA_HOME` pointing at it |
| Android SDK | platform `android-37.0`, build-tools, platform-tools | `sdkmanager "platforms;android-37.0"` (the package name carries `.0`) |
| Android NDK | `29.0.14206865` | as `Source/Android/app/build.gradle.kts` asks |
| CMake | `3.31.6` | installed into the SDK (`sdkmanager "cmake;3.31.6"`) and named in `local.properties` |
| Gradle | the wrapper (9.6.1) | no separate install |
| Git | any recent | for the submodules |

## Get the source

```powershell
git clone --recurse-submodules <this repository> SM2QuestVR
```

Two submodule pins of DolphinXR point at commits their upstreams no longer serve; this repository pins published
equivalents instead:

- `Externals/OpenXR`: `release-1.1.58` (`472d817`). DolphinXR's `OpenXR.patch` (static loader, no exceptions in the
  loader's JSON) is done in `CMakeLists.txt` instead of patching the submodule.
- `Externals/fmt/fmt`: `5da4e9a3`.

Qt is not needed for the Android build.

## Build the APK

`Source/Android/local.properties`:

```properties
sdk.dir=C\:\\path\\to\\android-sdk
cmake.dir=C\:\\path\\to\\android-sdk\\cmake\\3.31.6
```

Then, from `Source/Android`:

```powershell
.\gradlew.bat app:assembleQuestDebug --console=plain
```

(`app:assembleQuestRelease` for a release build, signed with your own key.) The APK lands in
`Source/Android/app/build/outputs/apk/quest/debug/`. A first build compiles all of Dolphin for arm64 and takes a while;
later builds are incremental.

## The VR data

| Path | What it is |
|---|---|
| `Data/Sys/GameSettingsVR/GK2E52.ini` | Spider-Man 2's VR profile: scale, Camera Anchor, the overrides (the glow pass; the HUD and minimap hidden in first person), the VR patches on |
| `Data/Sys/VRPatches/GK2E52/*.lua` | The VR patches (first person, web swinging, combat), Lua 5.4 on DolphinXR's patch API |
| `Data/Sys/GameSettings/GK2*.ini` | SM2 Enhanced's codes and settings for each version |
| `Data/Sys/Profiles/GCPad/Spider-Man 2 VR.ini` | The Touch controllers' profile |

The game's memory map the patches rely on (USA, rig-verified) is documented in the patches' headers.

## The PC test rig

Any DolphinXR 0.6 PC build with `AgentServer = True` in `GFX.ini [VR]` exposes the Agent Server (MCP over HTTP) on
`127.0.0.1:7311`: screenshots, draws, memory reads and watches, breakpoints, and live reloading of the VR patches.
Visual checks of VR (the anchor, scale, the HUD) need a headset.
