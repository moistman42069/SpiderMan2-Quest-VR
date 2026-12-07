# Credits

Spider-Man 2 Quest VR is built directly on other people's work. Every one of them made it possible.

| Who | What | Used for |
|-----|------|----------|
| **John Swing** (JohnSwingMods) | [SM2 Enhanced](https://github.com/JohnSwingMods/sm2-enhanced) (GPL-3.0) | The base of everything Spider-Man 2 here: its codes and settings for all five versions (60 fps, no motion blur, 16:9 and the round HUD, the cameras, dive, wall-run, web-zip and landing momentum, suit switch, teleport, time of day, and the rest of its 65 codes), its Android export (game settings, controller profile, 100% saves), its ModDB catalogue (what the HD packs are and where their files go), and its research into the game's memory (Spider-Man's object and skeleton, the camera, the pad, the map and pause state), which our VR patches read. Built on directly. |
| **iChris4** | [DolphinXR](https://github.com/iChris4/dolphinXR) (GPL-2.0-or-later) | The whole emulator and VR engine underneath: Dolphin with OpenXR on the Quest, VR game profiles and overrides, Lua VR patches, the Camera Anchor, the in-game VR menu, the Agent Server we found the game's memory with. This repository is a fork of it. |
| **The Dolphin Emulator Project** | [Dolphin](https://github.com/dolphin-emu/dolphin) (GPL-2.0-or-later) | The GameCube emulator DolphinXR is built on. |
| **RE_Mods** | [Spider-Man 2: RE](https://www.moddb.com/mods/spider-man-2-re-alpha) (ModDB) | The HD texture pack (city, characters, interface, buttons) and its suits, offered for download from its own page; never bundled. |
| **ThunderTurtle** | Unofficial Update Pack V2.3, Vanilla Suit Colors HD (ModDB) | HD texture updates, offered for download from their pages; never bundled. Also credited by SM2 Enhanced for codes. |
| **JayeSGee** | Fresh Start, Fantastic Spider-Man, Zombie Hunter, Spider-Armor MK I, Philly suits, LifeGeeksYT's Spider-Mods (ModDB) | Suits, offered for download from their pages; never bundled. |
| **KomandoUgur** | 2003 Beta Suit Mod (ModDB) | A suit, offered for download from its page; never bundled. |
| **LifeGeeksYT** | Spider-Mods (with JayeSGee) | Suits, credited by SM2 Enhanced. |
| **The Khronos Group** | OpenXR SDK (Apache-2.0) | VR on the Quest (through DolphinXR). |
| **Andy Alpa** | [Batman: Arkham Knight VR](https://github.com/andyalpa/Batman-Arkham-Knight-VR) | Studied for the combat: how motion punches pick a target, lunge, chain and counter, and how fingers settle on surfaces. Ideas only; our combat is our own code on Spider-Man 2's own moves. |
| Also studied | Luke Ross's R.E.A.L. VR mod (Marvel's Spider-Man Remastered; closed, ideas from what is public only), the Marvel's Spider-Man 2 PC fan VR mod (motion swinging and punching), [talkol/spiderman](https://github.com/talkol/spiderman) (WebVR swing physics), Camouflaj's Batman: Arkham Shadow (design only; none of its assets) | Ideas only, no code: the swing pose when a web is shot, swinging steered by the web hand, swing physics feel, motion punches and lunges. |
| Our Silent Hill 3, Ratchet & Clank and Jak and Daxter Quest VR ports | The VR layer and the launcher | Reused and adapted: options with plain names and help, the hints, the wrist HUD idea, the arm IK (VRArmIK, MIT, by Mathias Parger), hands and fingers, a sound and a vibration for every action, run logs and reports. |

Spider-Man is a trademark of Marvel. Spider-Man 2 (2004) was developed by Treyarch and published by Activision. This is
an unofficial fan project, not affiliated with or endorsed by any of them; it includes no game files: it runs your own
copy of the GameCube disc. The ModDB packs are downloaded by the player from their authors' own pages.

## About the projects without a license

Andy Alpa's Batman: Arkham Knight VR repository has no license file: we read it for ideas only and copy none of its
code or files. If any of its files are ever used, they will be listed in NOTICE, with Andy's permission, before a
release.
