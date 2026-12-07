-- Spider-Man 2 (GameCube, with or without SM2 Enhanced's codes): webs with your hands.
--
-- The game's own moves do the work; the hands choose them:
-- - Either trigger shoots a web from that hand: aimed above the horizon (or in the air, on a wall) he swings (R);
--   aimed lower on the ground it is a web shot at an enemy (Y: a tap disarms, holding ties him up).
-- - While he swings, the hand that holds the web steers: the swing goes where it points (the main stick), until you
--   push the left stick yourself.
-- - A quick pull of the web hand toward you, or both triggers: a web zip (L + R) where the hand points.
-- - The left stick pushed all the way on the ground sprints (L); the left trigger no longer does, it is a web.
-- - Falling, both arms pointed down: SM2 Enhanced's dive (its L3, D-pad down on the GameCube).
-- A vibration answers each one.
--
-- The game's stick is relative to its chase camera (rig ok: x = the camera's right row, y = its forward row,
-- flattened), so a direction from the hands is turned into the world (reference space -> the game camera's view
-- space, from the head's two poses -> the world by the camera's rows) and then into the stick. While this patch holds
-- the stick it raises sm2_webs_stick (first-person.lua then leaves the stick as set); it leaves the stick to
-- combat.lua while that one raises sm2_combat.
--
-- Memory: notes/gk2e52-ram.md (USA; rig-verified). The controller profile keeps the classic triggers (left L, right
-- R): this patch forces them while it runs and gives them back when it stops, so the game is never without them.
--
-- SPDX-License-Identifier: GPL-3.0-or-later (Spider-Man 2 Quest VR; DolphinXR's patch API is GPL-2.0-or-later)

patch = {
  title = "Webs with your hands",
  author = "Spider-Man 2 Quest VR",
  version = "0.1",
  description = "Either trigger swings from that hand, steered by where it points; aimed low on the ground it shoots "
    .. "a web at an enemy. Pull the web hand to web-zip. The stick pushed all the way sprints. Arms down while "
    .. "falling: dive.",
  games = {"GK2E52", "GK2P52", "GK2D52", "GK2F52"},
  settings = {
    {name = "steer", label = "Steer with the web hand", type = "bool", default = true,
     description = "While he swings, he goes where the hand holding the web points. Pushing the left stick steers "
       .. "as usual."},
    {name = "low_web", label = "Web shots aimed low", type = "bool", default = true,
     description = "On the ground, a trigger aimed below the line shoots a web at an enemy (tap: disarm, hold: tie "
       .. "up) instead of swinging."},
    {name = "web_angle", label = "Swing above", unit = "deg", default = 5, min = -30, max = 45, step = 1,
     description = "How high the hand must point for the trigger to swing on the ground."},
    {name = "zip_pull", label = "Pull to web-zip", type = "bool", default = true,
     description = "While a web is out, a quick pull of that hand toward you zips where it pointed."},
    {name = "zip_speed", label = "Pull speed", unit = "m/s", default = 1.8, min = 0.8, max = 4, step = 0.1},
    {name = "auto_sprint", label = "Sprint with the stick", type = "bool", default = true,
     description = "The left stick pushed all the way sprints on the ground (the game's L)."},
    {name = "sprint_at", label = "Sprint from", default = 0.92, min = 0.6, max = 1, step = 0.01},
    {name = "dive", label = "Dive with your arms", type = "bool", default = true,
     description = "Falling, point both arms down: SM2 Enhanced's dive."},
    {name = "haptics", label = "Vibration", type = "bool", default = true},
    {name = "debug", label = "Log the webs", type = "bool", default = false},
  },
}

local CAM_PTR = 0x8056D584
local HERO = 0x80ACAEE0
local HERO_NAME = 0x4845524F        -- "HERO"
local CHASE1, CHASE2 = 0x43484153, 0x455F4341  -- "CHASE_CA"
local PAUSE = 0x8056B9BB
local MAP = 0x8056B8EC
local STATE = 0x80AD1A04             -- u32: 1 ground, 2 wall/ceiling, 4/5 air, 6 wall run, 8 pole
local HANDS = {"left", "right"}
local TRIGGER_ON, TRIGGER_OFF = 0.55, 0.35

-- What this patch forces, so it is given back exactly once.
local forced = {}
local function force(name, value)
  if forced[name] ~= value then
    pad.set_value(1, name, value)
    forced[name] = value
  end
end
-- A button held by this patch: held again every field while wanted (combat.lua may have released it), let go once.
local function press(name, down)
  local key = "press:" .. name
  if down then
    pad.set_button(1, name, true)
    forced[key] = true
  elseif forced[key] then
    pad.set_button(1, name, false)
    forced[key] = nil
  end
end
local stick_held, stick_flag_fields = false, 0
local function hold_stick(x, y)
  pad.set_stick(1, "Main Stick", x, y)
  stick_held = true
end
local function release_stick()
  if stick_held then
    pad.release(1, "Main Stick")
    stick_held = false
  end
end
local function release_all()
  for name, value in pairs(forced) do
    if name:sub(1, 6) == "press:" then
      pad.set_button(1, name:sub(7), false)
    else
      pad.release(1, name)
    end
  end
  forced = {}
  release_stick()
  stick_flag_fields = 0
  vr.set_flag("sm2_webs_stick", false)
end

local function buzz(hand, amplitude, seconds)
  if settings.haptics then vr.haptic(hand, amplitude, seconds) end
end

-- Reference space -> the game camera's view space: the head's rotation in each, q = q_view * conj(q_ref).
local qx, qy, qz, qw = 0, 0, 0, 1
local function update_ref_to_view()
  local ok1, _, _, _, ax, ay, az, aw = vr.raw_pose("head")
  local ok2, _, _, _, bx, by, bz, bw = vr.raw_pose("head", "view")
  if not ok1 or not ok2 then return false end
  ax, ay, az = -ax, -ay, -az   -- conj(a)
  qw = bw * aw - bx * ax - by * ay - bz * az
  qx = bw * ax + bx * aw + by * az - bz * ay
  qy = bw * ay - bx * az + by * aw + bz * ax
  qz = bw * az + bx * ay - by * ax + bz * aw
  return true
end

local function rotate(rx, ry, rz, rw, vx, vy, vz)
  -- v' = v + 2w (r x v) + 2 r x (r x v)
  local cx, cy, cz = ry * vz - rz * vy, rz * vx - rx * vz, rx * vy - ry * vx
  local dx, dy, dz = ry * cz - rz * cy, rz * cx - rx * cz, rx * cy - ry * cx
  return vx + 2 * (rw * cx + dx), vy + 2 * (rw * cy + dy), vz + 2 * (rw * cz + dz)
end

-- The chase camera's rows, flattened: right (Rx, Rz), forward (Fx, Fz); and its full rows for view -> world.
local cam = {}
local function read_camera(cam_m)
  local r0, r1, r2, _, u0, u1, u2, _, f0, f1, f2 = mem.f32s(cam_m, 11)
  if not f2 then return false end
  cam[1], cam[2], cam[3], cam[4], cam[5], cam[6], cam[7], cam[8], cam[9] = r0, r1, r2, u0, u1, u2, f0, f1, f2
  local rl = math.sqrt(r0 * r0 + r2 * r2)
  local fl = math.sqrt(f0 * f0 + f2 * f2)
  if rl < 1e-3 or fl < 1e-3 then return false end
  cam.rx, cam.rz, cam.fx, cam.fz = r0 / rl, r2 / rl, f0 / fl, f2 / fl
  return true
end

-- A direction in the reference space -> the main stick (x, y), scaled by how flat it is; nil when it points
-- straight up or down.
local function stick_from_ref(dx, dy, dz, full)
  local vx, vy, vz = rotate(qx, qy, qz, qw, dx, dy, dz)
  -- GX view -> the game's world: camera-local (vx, vy, -vz), then its rows (right, up, forward).
  local wx = vx * cam[1] + vy * cam[4] - vz * cam[7]
  local wz = vx * cam[3] + vy * cam[6] - vz * cam[9]
  local sx = wx * cam.rx + wz * cam.rz
  local sy = wx * cam.fx + wz * cam.fz
  local len = math.sqrt(sx * sx + sy * sy)
  if len < 0.15 then return nil end
  local scale = full and 1 or math.min(1, len / 0.5)
  return sx / len * scale, sy / len * scale
end

-- The hands (reference space): position, aim forward (-z of the aim pose), velocity from field to field.
local hand = {left = {}, right = {}}
local head = {}
local last_field = nil
local field_dt = 1 / 60

local function read_hands()
  local ok, px, py, pz = vr.raw_pose("head")
  if not ok then return false end
  head.x, head.y, head.z = px, py, pz
  for _, name in ipairs(HANDS) do
    local h = hand[name]
    local valid, hx, hy, hz, ax, ay, az, aw = vr.raw_pose(name)
    if valid then
      if h.x and h.valid then
        local vx, vy, vz = (hx - h.x) / field_dt, (hy - h.y) / field_dt, (hz - h.z) / field_dt
        h.vx = (h.vx or 0) * 0.4 + vx * 0.6
        h.vy = (h.vy or 0) * 0.4 + vy * 0.6
        h.vz = (h.vz or 0) * 0.4 + vz * 0.6
      else
        h.vx, h.vy, h.vz = 0, 0, 0
      end
      h.x, h.y, h.z = hx, hy, hz
      h.fx, h.fy, h.fz = rotate(ax, ay, az, aw, 0, 0, -1)
    else
      h.vx, h.vy, h.vz = 0, 0, 0
    end
    h.valid = valid
  end
  return true
end

-- How far a hand is from the head.
local function reach(h)
  local dx, dy, dz = h.x - head.x, h.y - head.y, h.z - head.z
  return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function gameplay_camera()
  local cam_obj = mem.u32(CAM_PTR)
  if not cam_obj or not mem.valid(cam_obj, 0x40) then return nil end
  if mem.u32(cam_obj + 0x10) ~= CHASE1 or mem.u32(cam_obj + 0x14) ~= CHASE2 then return nil end
  if (mem.u8(PAUSE) or 1) ~= 0 or (mem.u8(MAP) or 0) == 0x80 then return nil end
  if mem.u32(HERO + 0x10) ~= HERO_NAME then return nil end
  return mem.u32(cam_obj + 0x30)
end

-- Per press: which hand, and whether it swings or shoots a web.
local web = {hand = nil, mode = nil, zip_fields = 0, zip_cooldown = 0}
local trigger_on = {left = false, right = false}
local dive_fields, dive_cooldown = 0, 0
local steering = false

function on_load() release_all() end
function on_unload() release_all() end
function on_setting_changed() release_all() end
function on_state_loaded() release_all() end

function on_frame()
  local field = game.field()
  if last_field then field_dt = math.max(1, math.min(4, field - last_field)) / 60 end
  last_field = field

  local cam_m = (vr.active() and not vr.menu_open()) and gameplay_camera() or nil
  if not cam_m or not read_camera(cam_m) or not update_ref_to_view() or not read_hands() then
    if next(forced) or stick_held then release_all() end
    web.hand, web.mode = nil, nil
    trigger_on.left, trigger_on.right = false, false
    return
  end
  local state = mem.u32(STATE) or 1
  local airborne = state == 4 or state == 5
  local on_ground = state == 1
  local combat_owns = vr.flag("sm2_combat")

  -- The triggers, with hysteresis.
  for _, name in ipairs(HANDS) do
    local t = vr.axis(name, "trigger") or 0
    if trigger_on[name] then trigger_on[name] = t > TRIGGER_OFF else trigger_on[name] = t > TRIGGER_ON end
  end
  local both = trigger_on.left and trigger_on.right
  local one = (trigger_on.left and "left") or (trigger_on.right and "right") or nil

  local stick_x, stick_y = nil, nil
  local want_l, want_r, want_y = 0, 0, false

  if both then
    -- Both triggers: a web zip where the hands point (their average).
    local l, r = hand.left, hand.right
    want_l, want_r = 1, 1
    if web.mode ~= "zip" then
      buzz("left", 0.6, 0.08) buzz("right", 0.6, 0.08)
      web.mode, web.hand = "zip", nil
    end
    if l.valid and r.valid then stick_x, stick_y = stick_from_ref(l.fx + r.fx, l.fy + r.fy, l.fz + r.fz, true) end
  elseif one then
    local h = hand[one]
    if web.hand ~= one or web.mode == nil or web.mode == "zip" then
      -- A new press: swing or a web shot, decided once.
      local up = h.valid and h.fy or 1
      local low = settings.low_web and on_ground and up < math.sin(math.rad(settings.web_angle))
      web.hand, web.mode = one, low and "shot" or "swing"
      web.zip_fields = 0
      buzz(one, low and 0.25 or 0.35, 0.05)
    end
    if web.mode == "shot" then
      want_y = true
    else
      want_r = 1
      -- A quick pull of the web hand toward the head: a web zip (L + R) where it pointed.
      if settings.zip_pull and h.valid and web.zip_cooldown == 0 then
        local tx, ty, tz = head.x - h.x, head.y - h.y, head.z - h.z
        local tl = math.sqrt(tx * tx + ty * ty + tz * tz)
        if tl > 0.05 and (h.vx * tx + h.vy * ty + h.vz * tz) / tl > settings.zip_speed then
          web.zip_fields, web.zip_cooldown = 8, 40
          web.zip_x, web.zip_y = stick_from_ref(h.fx, h.fy, h.fz, true)
          buzz(one, 0.6, 0.08)
        end
      end
      if web.zip_fields > 0 then
        want_l = 1
        stick_x, stick_y = web.zip_x, web.zip_y
      elseif settings.steer and (airborne or state == 6) and h.valid then
        -- Steering: where the web hand points, unless the player pushes the left stick.
        local ux, uy = vr.axis("left", "thumbstick_x") or 0, vr.axis("left", "thumbstick_y") or 0
        if ux * ux + uy * uy < 0.35 * 0.35 then
          stick_x, stick_y = stick_from_ref(h.fx, h.fy, h.fz, false)
        end
      end
    end
  else
    web.hand, web.mode = nil, nil
    -- Sprint with the stick, on the ground or running up a wall.
    if settings.auto_sprint and (on_ground or state == 6) then
      local ux, uy = vr.axis("left", "thumbstick_x") or 0, vr.axis("left", "thumbstick_y") or 0
      if ux * ux + uy * uy >= settings.sprint_at * settings.sprint_at then want_l = 1 end
    end
  end
  if web.zip_fields > 0 then web.zip_fields = web.zip_fields - 1 end
  if web.zip_cooldown > 0 then web.zip_cooldown = web.zip_cooldown - 1 end

  -- The dive: falling, both arms out and pointed down.
  if dive_cooldown > 0 then dive_cooldown = dive_cooldown - 1 end
  if settings.dive and airborne and dive_cooldown == 0 and not one and not both then
    local l, r = hand.left, hand.right
    if l.valid and r.valid and l.fy < -0.7 and r.fy < -0.7 and reach(l) > 0.35 and reach(r) > 0.35 then
      dive_fields, dive_cooldown = 6, 60
      buzz("left", 0.4, 0.1) buzz("right", 0.4, 0.1)
    end
  end
  if dive_fields > 0 then dive_fields = dive_fields - 1 end

  -- Out to the game. combat.lua owns the stick and Y while it raises sm2_combat.
  force("Triggers/L", want_l) force("Triggers/L-Analog", want_l)
  force("Triggers/R", want_r) force("Triggers/R-Analog", want_r)
  press("D-Pad/Down", dive_fields > 0)
  if not combat_owns then press("Y", want_y) end

  if stick_x and not combat_owns then
    -- The flag goes up a field before the stick, so first-person.lua already leaves it alone.
    vr.set_flag("sm2_webs_stick", true)
    stick_flag_fields = stick_flag_fields + 1
    if stick_flag_fields > 1 then hold_stick(stick_x, stick_y) end
    steering = true
  elseif steering then
    release_stick()
    stick_flag_fields = 0
    vr.set_flag("sm2_webs_stick", false)
    steering = false
  end

  if settings.debug and field % 30 == 0 then
    log(string.format("state %d L %d R %d Y %s mode %s hand %s stick %s", state, want_l, want_r, tostring(want_y),
      tostring(web.mode), tostring(web.hand),
      stick_x and string.format("%.2f %.2f", stick_x, stick_y) or "-"))
  end
end
