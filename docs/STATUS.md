# Status of 0.1.0

What already works and what is still being made, item by item. *Rig* = checked on the PC test rig (DolphinXR 0.6 with
the Agent Server, the USA disc); *headset* = checked on a Quest. Nothing has been released yet.

Last updated: 2026-12-07.

## Done

| Item | Checked |
|---|---|
| The fork builds: DolphinXR's source, submodules pinned to published commits, CMake fixes for the OpenXR loader on Android | Native compile on Windows |
| Spider-Man 2's memory map: the camera, Spider-Man's object, state, body and 60-bone skeleton, pause, map, near plane, the camera update code | Rig |
| First person in Spider-Man's head: level and turning with his body whatever the chase camera does, his head hidden, a closer near plane, the game's camera back in cutscenes, menus and the map | Rig (math against the head's draw); headset next |
| The game's HUD and minimap hidden in first person only; the full-screen glow pass removed | Rig |
| The VR profile (scale 1 unit = 1 m, cinematic bars removed, virtual screen for menus) | Rig |
| Credits, notices, license (GPL-3.0-or-later) | - |

## Being made for 0.1.0

| Item | Notes |
|---|---|
| Web swinging with your hands | Either trigger, the web from that hand, steering with it, web zips, the swing pose |
| Combat | Punch to lunge, chains, re-targeting, uppercuts, hammers, dodges by leaning, web shots, grabs and throws, web zip to enemies, every Spider-Man 2 move and upgrade (docs/CONTROLS.md) |
| The Touch controller profile for Spider-Man 2 | |
| SM2 Enhanced's codes and settings for all five versions, on as SM2 Enhanced ships them | 60 fps checked on the Quest's CPU |
| Third person with comfort options | |
| Wrist HUD in first person, VR sounds and vibration for every action, hints | |
| Spider-Man's full body: arm IK, hands and fingers, legs in the air | |
| The launcher: disc import (ISO, CISO, GCZ, RVZ), one-tap setup, options with the VR menu's names, the ModDB packs in one tap, the 100% save, what's new, credits, Save a report | Original art only |
| UK, German, French and Italian versions | Memory addresses per version |

## Known limits

- VR visuals (scale, the anchor in motion, HUD placement) can only be judged on a headset; the PC rig checks memory and
  logic.
- Cutscene detection uses the camera's name (the gameplay camera is `CHASE_CAM`); every cutscene still has to be seen.
