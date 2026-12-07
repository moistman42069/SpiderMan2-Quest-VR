-- Spider-Man 2 (GameCube, NTSC-U, with or without SM2 Enhanced's codes): first-person view.
--
-- With Camera Anchor on, the VR camera is in Spider-Man's head: his head bone, read from his skeleton, composed
-- with the game camera. By default the view is level and turns with his body, so the game's chase camera, which
-- keeps swinging around him (and SM2 Enhanced's custom cameras), no longer moves the view. His head is hidden while
-- the view is inside it. During cutscenes, the map, the pause menu and other cameras (cinematics) the view goes back
-- to the game's camera, in stereo 3D: cutscenes play as 3D cinematics, never first person.
--
-- Memory (USA rev 0; UK/DE/FR share the program; see notes/gk2e52-ram.md, rig-verified):
-- - 0x8056D584 -> the active camera object; "CHASE_CAM" (name at + 0x10) is the gameplay camera. [cam + 0x30] -> its
--   world matrix, 4x4 rows (right, up, forward, position), meters, Y up.
-- - 0x80ACAEE0: Spider-Man's object ("HERO" at + 0x10). [+ 0xC] -> his body matrix (4x4 rows: right, up, forward,
--   position; level). [+ 0x134] -> his skeleton, [+ 0x138] = 60 bones, 4x4 world matrices 0x40 apart: bone 5 is the
--   head (rows: down, left, back), bone 4 the neck.
-- - The game's world is mirrored against GX view space (view = diag(1,1,-1) * inverse(camera), rig-checked against
--   the head's draw): every matrix goes to the engine mirrored (z negated) with its axes as right, up, back.
-- - 0x8056B9BB: not 0 while paused (also its slow motion); 0x8056B8EC: 0x80 while the big map is open.
--
-- SPDX-License-Identifier: GPL-3.0-or-later (Spider-Man 2 Quest VR; DolphinXR's patch API is GPL-2.0-or-later)

patch = {
  title = "First-person view",
  author = "Spider-Man 2 Quest VR",
  version = "0.1",
  description = "With Camera Anchor on, the VR camera is in Spider-Man's head: level and turning with his body "
    .. "whatever the game's camera does, his head hidden. Cutscenes, menus and the map use the game's camera in 3D.",
  games = {"GK2E52", "GK2P52", "GK2D52", "GK2F52"},
  scratch = 0x60,              -- the mirrored camera (+ 0) and body (+ 0x30) matrices the engine reads
  settings = {
    {name = "rotation", label = "View rotation", type = "choice",
     options = {"Level", "Fixed", "Full", "Camera"}, default = 0,
     description = "Level: turns with Spider-Man, the game's camera does not move the view. Fixed: your head does "
       .. "all the turning. Full: also his head's tilt and roll (flips and spins turn the view). Camera: the game's "
       .. "camera turns the view."},
    {name = "heading", label = "Turn with", type = "choice", options = {"His body", "His head"}, default = 0,
     description = "His body turns smoothly; his head also turns where he looks and in tricks."},
    {name = "stick", label = "Stick forward", type = "choice",
     options = {"Where you look (VR)", "Spider-Man's facing", "The game's camera"}, default = 0,
     description = "Where you look: up moves where your headset looks and left/right turn the view (Turn speed). "
       .. "Spider-Man's facing: up keeps him going straight, a sideways push turns him. The game's camera: as the game."},
    {name = "turn_speed", label = "Turn speed", unit = "deg/s", default = 150, min = 30, max = 360, step = 5},
    {name = "hide_head", label = "Hide his head", type = "bool", default = true,
     description = "His head is not drawn while the view is inside it."},
    {name = "near_clip", label = "Near clip", unit = "m", default = 0.12, min = 0.05, max = 0.4, step = 0.01,
     description = "What is closer than this to your eyes is not drawn (his mask and neck from inside). The game's "
       .. "own value (0.1) comes back outside first person."},
    {name = "up", label = "Eye height", unit = "m", default = 0.05, min = -0.3, max = 0.3, step = 0.01},
    {name = "forward", label = "Eye forward", unit = "m", default = 0.08, min = -0.3, max = 0.3, step = 0.01},
    {name = "smoothing", label = "Position smoothing", default = 0, min = 0, max = 0.9, step = 0.05,
     description = "Fraction of the last position kept per field. He moves fast: smoothing makes the view trail."},
    {name = "heading_smoothing", label = "Turn smoothing", default = 0.6, min = 0, max = 0.95, step = 0.05},
    {name = "stick_lead", label = "Stick lead (camera updates)", default = 0, min = 0, max = 3, step = 1},
    {name = "debug", label = "Log the anchor", type = "bool", default = false},
  },
}

local CAM_PTR = 0x8056D584
local HERO = 0x80ACAEE0
local HERO_NAME = 0x4845524F        -- "HERO"
local CHASE = {0x43484153, 0x455F4341, 0x4D000000}  -- "CHASE_CAM"
local PAUSE = 0x8056B9BB
local MAP = 0x8056B8EC
local NEAR = 0x8056BB24              -- the main view's near plane (r13 - 0x773C)
local GAME_NEAR = 0.1
local HEAD_BONE, NECK_BONE = 5, 4
local ROTATIONS = {"level", "fixed", "full", "camera"}

local head_t, cam_t, body_t = {}, {}, {}
local near_written = false

-- A 4x4 game matrix with rows (right, up, forward, position) -> GameCube Mtx rows, mirrored (z negated) with
-- columns (right, up, back): {X.x, Y.x, Z.x, T.x, X.y, ...}.
local function canonical(out, m0, m1, m2, m4, m5, m6, m8, m9, m10, m12, m13, m14)
  out[1], out[2], out[3], out[4] = m0, m4, -m8, m12
  out[5], out[6], out[7], out[8] = m1, m5, -m9, m13
  out[9], out[10], out[11], out[12] = -m2, -m6, m10, -m14
  return out
end

local function read_frame(out, address)
  local m0, m1, m2, _, m4, m5, m6, _, m8, m9, m10, _, m12, m13, m14 = mem.f32s(address, 15)
  if not m14 then return nil end
  return canonical(out, m0, m1, m2, m4, m5, m6, m8, m9, m10, m12, m13, m14)
end

-- The head bone: rows down (h0), left (h1), back (h2) -> right = -h1, up = -h0, forward = -h2.
local function read_head(out, address)
  local h0x, h0y, h0z, _, h1x, h1y, h1z, _, h2x, h2y, h2z, _, px, py, pz = mem.f32s(address, 15)
  if not pz then return nil end
  return canonical(out, -h1x, -h1y, -h1z, -h0x, -h0y, -h0z, -h2x, -h2y, -h2z, px, py, pz)
end

local function apply_options()
  local vr_stick = settings.stick == 0
  vr.set_camera_anchor_options{
    rotation = vr_stick and settings.rotation == 0 and "fixed" or ROTATIONS[settings.rotation + 1],
    up = settings.up, forward = settings.forward, upm = 1,
    up_axis = "y", forward_axis = "-z", bone_up_axis = "y",
    smoothing = settings.smoothing, heading_smoothing = settings.heading_smoothing,
    hide_radius = settings.hide_head and 0.2 or 0, hide_below = 0.04,
    stick = vr_stick and "head" or (settings.stick == 1 and "facing" or "camera"),
    stick_turn_speed = vr_stick and settings.turn_speed or 0,
    stick_lead = settings.stick_lead,
  }
end

-- Leaving first person (or never in it this field): the game's near plane back, the HUD flag down (the profile's
-- overrides hide the game's HUD and minimap only while sm2_first_person is raised: the wrist HUD replaces them).
local function restore_near()
  if near_written then
    mem.write_f32(NEAR, GAME_NEAR)
    near_written = false
  end
  vr.set_flag("sm2_first_person", false)
end

function on_load() apply_options() end
function on_setting_changed() apply_options() end
function on_unload() restore_near() end

local function is_chase_cam(cam)
  return mem.u32(cam + 0x10) == CHASE[1] and mem.u32(cam + 0x14) == CHASE[2] and
         (mem.u32(cam + 0x18) or 0) & 0xFFFF0000 == CHASE[3]
end

function on_frame()
  local cam = mem.u32(CAM_PTR)
  if not cam or not mem.valid(cam, 0x170) or not is_chase_cam(cam)
     or (mem.u8(PAUSE) or 1) ~= 0 or (mem.u8(MAP) or 0) == 0x80
     or mem.u32(HERO + 0x10) ~= HERO_NAME then
    restore_near()
    return
  end
  local cam_m = mem.u32(cam + 0x30)
  local bones = mem.u32(HERO + 0x134)
  local body = mem.u32(HERO + 0xC)
  if not cam_m or not bones or not body or mem.u32(HERO + 0x138) ~= 60 or not mem.valid(bones, 60 * 0x40) then
    restore_near()
    return
  end
  -- combat.lua and web-swing.lua aim moves with the stick relative to the game's camera: while they hold it (their
  -- flags go up a field before they touch it), the anchor's stick mode leaves it as set.
  vr.set_camera_anchor_stick(not (vr.flag("sm2_combat") or vr.flag("sm2_webs_stick")))
  if not read_frame(cam_t, cam_m) or not read_head(head_t, bones + HEAD_BONE * 0x40) then
    restore_near()
    return
  end
  if mem.scratch == 0 then return end
  mem.write_f32s(mem.scratch, table.unpack(cam_t))
  local heading = nil
  if settings.heading == 0 and read_frame(body_t, body) then
    mem.write_f32s(mem.scratch + 0x30, table.unpack(body_t))
    heading = mem.scratch + 0x30
  end
  local ok = vr.set_camera_anchor_matrices(head_t, mem.scratch, "world", heading)
  if ok and vr.camera_anchor_active() then
    mem.write_f32(NEAR, settings.near_clip)
    near_written = true
    vr.set_flag("sm2_first_person", true)
  else
    restore_near()
  end
  if settings.debug and game.field() % 60 == 0 then
    local a = {vr.camera_anchor()}
    if a[1] then
      log(string.format("anchor t (%.3f %.3f %.3f) fwd(-z) (%.3f %.3f %.3f) ok=%s",
        a[4], a[8], a[12], -a[3], -a[7], -a[11], tostring(ok)))
    else
      log("no anchor composed, ok=" .. tostring(ok))
    end
  end
end
