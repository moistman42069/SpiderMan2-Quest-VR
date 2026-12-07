# Spider-Man 2 Quest VR: the controls

Where each of Spider-Man 2's actions is in VR, in first person and third person. Every VR gesture also keeps its
button, so the game can always be played the classic way. The VR patches that turn gestures into the game's own moves
are `Data/Sys/VRPatches/GK2E52/` (`first-person.lua`, `web-swing.lua`, `combat.lua`); the controller profile is
`Data/Sys/Profiles/GCPad/Spider-Man 2 VR.ini`.

The **Status** column is honest: *works* = checked on the PC test rig, *made* = written and waiting for a headset
test, *coming* = part of 0.1.0, still being made.

## The game's buttons (GameCube) and where they are

Spider-Man 2's own controls, with SM2 Enhanced's additions, mapped onto the Touch controllers.

| The game's action | GameCube | Quest | Status |
|---|---|---|---|
| Move | Main stick | Left stick (toward where you look, by default) | works |
| Turn the view | (camera) | Right stick: smooth turn (speed in the VR menu) | works |
| Jump (hold: charged jump) | A | A | works |
| Attack / act | B | B, or punch (below) | works (button) / coming (punch) |
| Dodge / stick to a wall | X | X, or lean (below) | works (button) / coming (lean) |
| Web: tap = disarm, hold = tie up, near a civilian = help | Y | Y, or a web shot from your hand | works (button) / coming (hand) |
| Web swing | R | **Either trigger** (or either grip: your choice, changeable in the game): the web leaves from that hand, which makes Spider-Man's web-shooting hand shape | made (trigger) / coming (grip choice, hand shape) |
| Web zip | L + R | Both triggers, or a pull with the web hand | coming |
| Sprint | L | Push the left stick all the way, or the left stick click | coming |
| Grapple | Y + X | Grab with both grips by an enemy | coming |
| Spider-Reflexes (slow motion) | Z | Right stick click | works (button) |
| Lock the camera on an enemy | D-pad down | Both grips held without a target in reach | coming |
| Pause / the game's menu | Start | Left menu button | works |
| The city map | (game menu) | A button press opens the game's own 3D map; optionally on your wrist too (look at the inside of your wrist; off by default, and never while you swing) | coming |
| VR menu (the port's options) | - | Left stick click | works (DolphinXR's VR menu) |

## Combat (in the spirit of Arkham Shadow)

The game's own moves do the work: its animations, its damage, how enemies react. Your gestures choose the move and
aim it, and the view keeps you inside Spider-Man.

| Gesture | What Spider-Man does | Status |
|---|---|---|
| **Punch toward an enemy** | Turns to the enemy nearest your punch and lunges at him with the game's attack | coming |
| **Keep punching, left and right** | Chains the combo (B, B, B...) in your rhythm | coming |
| **Punch toward another enemy** | Re-targets: the next hit lunges to him | coming |
| **Uppercut** (fist moving up) | Launchers: Rising Knee Kick, Jaw Launcher | coming |
| **Hammer** (both fists down) | Earth Breaker Punch | coming |
| **Hold A, then punch** | Hero Punch (A charges the jump meter, as in the game) | made |
| **Lean left or right** when his head flashes (spider-sense) | Dodge; punch or web right after for the counters (Counter Elbow, Uppercut, Flip Kick, Web Hammer, Impact Web, Web Slam) | coming |
| **Web shot at an enemy** (aim the hand, trigger) | Tap: disarm; hold: tie him up; aim at a post after a combo: Web Hanger | coming |
| **Web, then yank your hand back** | Yank Behind | coming |
| **Web, then swing your hand down again and again** | Multi Web Hammer (in the air: Air Web Slam) | coming |
| **Grab with both grips** by an enemy | Grapple; let go while swinging your hands: throw him (in the air, down: Air Pile Driver) | coming |
| **Point at a far enemy, both triggers** | Web zip to him and land in the attack (Spider Missile style entry) | coming |
| **Punch while swinging** | Cannonball Kick | coming |

Every upgrade from the game's store works as it does in the game, because the gestures press the game's own combos.
A vibration answers every gesture (made) and a sound will too (coming). Hit-stop, camera shake, a screen flash and
slow motion on finishers are coming as options, **off** by default.

## Swinging and moving

| Gesture | What Spider-Man does | Status |
|---|---|---|
| Trigger with a hand raised | Shoots a web from that hand and swings; he takes the real swing pose | coming |
| Steer with the hand that holds the web | The swing turns toward where that hand points | coming |
| Let go of the trigger at the bottom of the swing | Released with the swing's speed (SM2 Enhanced keeps it) | coming |
| Both triggers, a pull toward you | Web zip | coming |
| A, held | Charged jump; with both webs: Slingshot Jump | works (button) |
| Push the left stick all the way | Sprint (and wall sprint on a wall) | coming |
| A in the air | The game's air tricks | works (button) |
| SM2 Enhanced's dive | Left stick click while falling | coming |

## Views

- **First person** (default): the view is in Spider-Man's head, level and turning with his body, whatever the game's
  camera does. His head is hidden from inside; your own head turns freely. *Works on the PC rig; headset test next.*
- **Third person**: the game's camera, in 3D, with comfort options. *Coming.*
- **Cutscenes, the map, menus**: always the game's camera, in 3D, as cinematics, never first person. *Works.*
- **HUD**: in first person, a wrist HUD (health, Hero points, the minimap); in third person, the game's own HUD.
  Never both. *First person hides the game's HUD and minimap (works); the wrist HUD is coming.*

Every control and option has the same name in the launcher and in the in-game VR menu.
