<h1 align=center>Spider-Man 2 Quest VR</h1>

<p align=center><b>v0.1.0 (in development)</b> · standalone Meta Quest 3 (Quest 2, Pro, 3S too) · unofficial fan port · testers wanted soon</p>

Spider-Man 2 (the 2004 GameCube game) in VR, standalone on the Quest, running **your own copy of the disc**, with
**every feature of [SM2 Enhanced](https://github.com/JohnSwingMods/sm2-enhanced)** by John Swing built in and a VR
layer on top: hand-driven web swinging, physical combat in the spirit of Arkham Shadow, Spider-Man's full body, a
VR menu, hints, and cutscenes as 3D cinematics.

It is a fork of [DolphinXR](https://github.com/iChris4/dolphinXR) by iChris4 (Dolphin with OpenXR, the VR fork of the
[Dolphin emulator](https://dolphin-emu.org/)), with Spider-Man 2 built in: SM2 Enhanced's codes, settings, saves,
suits and HD textures, the game's VR profile and VR patches, and a launcher of its own. The VR layer carries over
the work of our Silent Hill 3, Ratchet & Clank and Jak and Daxter Quest VR ports. Everyone is credited in
[CREDITS.md](CREDITS.md) and [NOTICE](NOTICE).

> [!NOTE]
> No game files are included. You need your own disc of **Spider-Man 2 for GameCube** (USA `GK2E52`; the UK, German,
> French and Italian releases are planned, as SM2 Enhanced supports them), as an ISO, CISO, GCZ or RVZ image. The
> launcher finds it on the headset and sets everything up.

> [!IMPORTANT]
> **Status: in development.** The first release (0.1.0) is being built now and has not been published. This page
> describes what it is for; [docs/STATUS.md](docs/STATUS.md) says, item by item, what already works and what is
> still being made.

## What 0.1.0 is for

**Spider-Man 2 Enhanced, all of it**
- SM2 Enhanced's codes and settings for every version: 60 fps, no motion blur, 16:9 with the round HUD, the new
  cameras, L3 dive, wall runs and web zips that keep your speed, landing momentum, the suit switch, and every one of
  its 65 codes as a plain-named switch (fly, unlimited reflexes, time of day, empty city, and the rest)
- Its in-game menu's features in the VR menu: suits live, codes on and off, the 3D city map with fast travel, time
  of day, music
- The ModDB HD texture and suit packs (Spider-Man 2: RE and its add-ons) installed in one tap from their own pages
- The 100% save, added to the memory card with one button, only if you want it

**VR**
- First person in Spider-Man's head, level whatever the game's camera does, or third person in 3D; cutscenes always
  as 3D cinematics, never first person
- Web swinging driven by your hands: a web from either hand on its trigger, Spider-Man in the real swing pose,
  steering with the hand that holds the web, web zips with a pull
- Combat in the spirit of Arkham Shadow, proper and weighty: punch toward an enemy and you lunge at him, chain your
  hits, punch toward another to lunge to him, web-zip to enemies, uppercuts, hammers, grabs and throws, webbing
  enemies up, dodges with your body, Spider-Reflexes, every Spider-Man 2 move and upgrade; flashy impact effects
  exist as options and are off by default
- Spider-Man's full body: arms and hands following yours, fingers closing on what they touch, legs moving
  naturally in the air
- A Spider-Man VR menu, a wrist HUD in first person (the game's own HUD in third person, never both), hints,
  vibration and a sound for every action
- Every option in the launcher and in the in-game VR menu, under the same name; the port's VR features on by
  default, gameplay changes off unless SM2 Enhanced turns them on

## Install (when 0.1.0 is out)

1. Install `SpiderMan2QuestVR-0.1.0.apk` (developer mode; SideQuest or adb).
2. Copy your Spider-Man 2 disc image to the headset (any folder, e.g. Download).
3. Open **Spider-Man 2 Quest VR**: it finds the disc, sets everything up, and offers the HD textures and the 100%
   save.
4. **PLAY IN VR.**

Reports from a headset are very welcome: the launcher's **Save a report** collects the logs.

## Controls

[docs/CONTROLS.md](docs/CONTROLS.md): every VR gesture and button, and which Spider-Man 2 move each one makes.

## Building

[docs/BUILDING.md](docs/BUILDING.md): the Android (Quest) APK on Windows, and the PC build used as a test rig.

## License

GNU General Public License v3.0 or later ([LICENSES/GPL-3.0-or-later.txt](LICENSES/GPL-3.0-or-later.txt)).
Dolphin and DolphinXR are GPL-2.0-or-later ([COPYING](COPYING), [LICENSES/](LICENSES)); SM2 Enhanced is
GPL-3.0, so the combined work is GPL-3.0-or-later. Third-party components keep their own licenses (see
[NOTICE](NOTICE) and `Externals/`). The original Dolphin/DolphinXR readme is
[docs/README-DolphinXR.md](docs/README-DolphinXR.md).

---

*Spider-Man 2 Quest VR is an unofficial fan project. It is not affiliated with or endorsed by Marvel, Activision,
Treyarch, Nintendo or Meta. Spider-Man is a trademark of Marvel; Spider-Man 2 (2004) is © its owners. No game files
are included: it runs your own copy of the game.*
