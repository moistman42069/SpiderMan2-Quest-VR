-- Spider-Man 2 (GameCube, with or without SM2 Enhanced's codes): combat with your body, in the spirit of Arkham
-- Shadow.
--
-- The game's own moves do the work (its animations, damage, how enemies react, every upgrade bought in its store);
-- the gestures choose them and aim them:
-- - Punch: the main stick turns toward where the punch goes and the game's attack (B) fires: Spider-Man lunges at
--   the enemy in that direction, as the game picks targets by the stick. Keep punching, left and right, to chain the
--   combo; punch toward another enemy and the next hit lunges to him.
-- - Uppercut (a fist driven up): Rising Knee Kick (B, Y, A), or an attack and a jump.
-- - Hammer (both fists down together): Earth Breaker Punch (Y, B, A).
-- - Lean left or right (or duck) on the ground: a dodge (X) that way; punch or web right after for the counters.
-- - Grab with both grips, hands in front: Grapple (Y + X); both fists slammed down while holding: X (Air Pile
--   Driver in the air).
-- - Hero Punch stays the game's: hold A to charge, then punch.
-- - In first person the right stick is the D-pad (the game's camera does not move the view there): down locks on
--   (and dives in the air with SM2 Enhanced), up, left and right as the game and SM2 Enhanced use them.
-- A vibration answers every gesture. The web shots and swinging are web-swing.lua's (the triggers).
--
-- Directions: reference space -> the game camera's view space (from the head's two poses) -> the world (the
-- camera's rows) -> the stick (rig ok: x = the chase camera's right row, y = its forward row, flattened). While a
-- move runs this patch raises sm2_combat a field before it touches the stick: first-person.lua leaves the stick as set
-- and web-swing.lua leaves the stick and Y alone.
--
-- SPDX-License-Identifier: GPL-3.0-or-later (Spider-Man 2 Quest VR; DolphinXR's patch API is GPL-2.0-or-later)

patch = {
  title = "Combat with your body",
  author = "Spider-Man 2 Quest VR",
  version = "0.1",
  description = "Punch toward an enemy to lunge at him and chain the combo, uppercut and hammer for the finishers, "
    .. "lean to dodge, grab with both grips. The game's own moves, aimed by your hands.",
  games = {"GK2E52", "GK2P52", "GK2D52", "GK2F52"},
  settings = {
    {name = "punch", label = "Punch to attack", type = "bool", default = true},
    {name = "punch_speed", label = "Punch speed", unit = "m/s", default = 2.0, min = 1.0, max = 5.0, step = 0.1,
     description = "How fast a fist must move to count as a punch."},
    {name = "fist", label = "Only with a closed fist", type = "bool", default = false,
     description = "Punches count only while that hand's grip is held."},
    {name = "aim", label = "Lunge where you punch", type = "bool", default = true,
     description = "He turns toward the enemy your punch goes at. Off: he attacks whoever the game picks."},
    {name = "uppercut", label = "Uppercut", type = "choice",
     options = {"Rising Knee Kick", "Attack, then jump", "A normal punch"}, default = 0},
    {name = "hammer", label = "Hammer: Earth Breaker", type = "bool", default = true,
     description = "Both fists down together."},
    {name = "dodge", label = "Dodge by leaning", type = "bool", default = true,
     description = "Lean or step left or right quickly, or duck, on the ground."},
    {name = "lean_speed", label = "Lean speed", unit = "m/s", default = 1.2, min = 0.5, max = 3.0, step = 0.1,
     description = "How fast the head must move sideways for a dodge: higher if walking around the room dodges."},
    {name = "grapple", label = "Grab with both grips", type = "bool", default = true},
    {name = "dpad", label = "Right stick as the D-pad (first person)", type = "bool", default = true,
     description = "Down locks on to an enemy (in the air: SM2 Enhanced's dive); up, left and right as the game."},
    {name = "third_person", label = "Gestures in third person too", type = "bool", default = true},
    {name = "haptics", label = "Vibration", type = "bool", default = true},
    {name = "haptic_strength", label = "Vibration strength", default = 0.7, min = 0.1, max = 1, step = 0.05},
    {name = "debug", label = "Log the moves", type = "bool", default = false},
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
local OTHER = {left = "right", right = "left"}
local DPAD = {"D-Pad/Up", "D-Pad/Down", "D-Pad/Left", "D-Pad/Right"}
local HOLD, GAP = 4, 3               -- fields a button is held, and released between two presses of a combo

local function buzz(hand, amplitude, seconds)
  if settings.haptics then vr.haptic(hand, math.min(1, amplitude * settings.haptic_strength), seconds) end
end

-- Reference space -> the game camera's view space: the head's rotation in each, q = q_view * conj(q_ref).
local qx, qy, qz, qw = 0, 0, 0, 1
local function update_ref_to_view()
  local ok1, _, _, _, ax, ay, az, aw = vr.raw_pose("head")
  local ok2, _, _, _, bx, by, bz, bw = vr.raw_pose("head", "view")
  if not ok1 or not ok2 then return false end
  ax, ay, az = -ax, -ay, -az
  qw = bw * aw - bx * ax - by * ay - bz * az
  qx = bw * ax + bx * aw + by * az - bz * ay
  qy = bw * ay - bx * az + by * aw + bz * ax
  qz = bw * az + bx * ay - by * ax + bz * aw
  return true
end

local function rotate(rx, ry, rz, rw, vx, vy, vz)
  local cx, cy, cz = ry * vz - rz * vy, rz * vx - rx * vz, rx * vy - ry * vx
  local dx, dy, dz = ry * cz - rz * cy, rz * cx - rx * cz, rx * cy - ry * cx
  return vx + 2 * (rw * cx + dx), vy + 2 * (rw * cy + dy), vz + 2 * (rw * cz + dz)
end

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

-- A direction in the reference space -> the main stick at full tilt; nil when it is (almost) vertical.
local function stick_from_ref(dx, dy, dz)
  local vx, vy, vz = rotate(qx, qy, qz, qw, dx, dy, dz)
  local wx = vx * cam[1] + vy * cam[4] - vz * cam[7]
  local wz = vx * cam[3] + vy * cam[6] - vz * cam[9]
  local sx = wx * cam.rx + wz * cam.rz
  local sy = wx * cam.fx + wz * cam.fz
  local len = math.sqrt(sx * sx + sy * sy)
  if len < 0.15 then return nil end
  return sx / len, sy / len
end

-- The head and hands in the reference space, with velocities from field to field.
local head = {vx = 0, vy = 0, vz = 0}
local hand = {left = {armed = true, since = 99}, right = {armed = true, since = 99}}
local field_dt, last_field = 1 / 60, nil

local function track(t, ok, x, y, z)
  if ok then
    if t.x and t.ok then
      t.vx = (t.vx or 0) * 0.4 + (x - t.x) / field_dt * 0.6
      t.vy = (t.vy or 0) * 0.4 + (y - t.y) / field_dt * 0.6
      t.vz = (t.vz or 0) * 0.4 + (z - t.z) / field_dt * 0.6
    else
      t.vx, t.vy, t.vz = 0, 0, 0
    end
    t.x, t.y, t.z = x, y, z
  else
    t.vx, t.vy, t.vz = 0, 0, 0
  end
  t.ok = ok
end

local function read_body()
  local ok, x, y, z, ax, ay, az, aw = vr.raw_pose("head")
  track(head, ok, x, y, z)
  if not ok then return false end
  -- The head's level forward and right.
  local fx, _, fz = rotate(ax, ay, az, aw, 0, 0, -1)
  local fl = math.sqrt(fx * fx + fz * fz)
  if fl < 1e-3 then return false end
  head.fx, head.fz = fx / fl, fz / fl
  head.rx, head.rz = -head.fz, head.fx
  for _, name in ipairs(HANDS) do
    local h = hand[name]
    local valid, hx, hy, hz = vr.raw_pose(name)
    track(h, valid, hx, hy, hz)
    h.grip = vr.axis(name, "squeeze") or 0
    h.trigger = vr.axis(name, "trigger") or 0
    h.since = h.since + 1
  end
  return true
end

-- The move sequencer: steps of buttons held with the stick, released between steps.
local queue = {}            -- {buttons = {...}, x = , y = , hold = , gap = }
local step, step_field = nil, 0
local flag_up = false       -- sm2_combat raised in an earlier field
local stick_held = false
local pressed = {}          -- buttons this patch holds
local idle_fields = 0

local function set_buttons(list)
  local want = {}
  if list then for _, b in ipairs(list) do want[b] = true end end
  for b in pairs(pressed) do
    if not want[b] then pad.set_button(1, b, false) pressed[b] = nil end
  end
  for b in pairs(want) do pad.set_button(1, b, true) pressed[b] = true end
end

local function release_everything()
  set_buttons(nil)
  if stick_held then pad.release(1, "Main Stick") stick_held = false end
  queue, step = {}, nil
  flag_up = false
  idle_fields = 0
  vr.set_flag("sm2_combat", false)
end

local function enqueue(buttons, x, y, hold, gap)
  if #queue >= 4 then return end
  queue[#queue + 1] = {buttons = buttons, x = x, y = y, hold = hold or HOLD, gap = gap or GAP}
end

-- One field of the sequencer. Returns whether it holds anything.
local function run_sequencer()
  if not step and #queue > 0 then
    if not flag_up then
      -- The flag first: first-person.lua and web-swing.lua see it from the next field.
      vr.set_flag("sm2_combat", true)
      flag_up = true
      return true
    end
    step = table.remove(queue, 1)
    step_field = 0
  end
  if step then
    step_field = step_field + 1
    if step.x then
      pad.set_stick(1, "Main Stick", step.x, step.y)
      stick_held = true
    end
    if step_field <= step.hold then
      set_buttons(step.buttons)
    else
      set_buttons(nil)
      if step_field >= step.hold + step.gap then step = nil end
    end
    idle_fields = 0
    return true
  end
  if flag_up then
    -- A couple of fields with the stick still held, so the move's direction stays until it started; then all back.
    idle_fields = idle_fields + 1
    if idle_fields >= 2 then
      if stick_held then pad.release(1, "Main Stick") stick_held = false end
      vr.set_flag("sm2_combat", false)
      flag_up = false
      idle_fields = 0
    end
    return true
  end
  return false
end

-- Where a move goes: the velocity's level direction, or where the head looks when it is (almost) vertical.
local function aim_stick(dx, dy, dz)
  if not settings.aim then return nil, nil end
  local x, y = stick_from_ref(dx, dy, dz)
  if not x then x, y = stick_from_ref(head.fx, 0, head.fz) end
  return x, y
end

local pending_down = nil    -- {hand, field, dx, dy, dz}: one fist down, waiting for the other (a hammer)
local dodge_fields, dodge_cooldown = 0, 0
local grapple = {active = false, edge = {left = -99, right = -99}, was = {left = false, right = false}, slam = 0}
local dpad_held = nil

local function punch_kind(name, h, field)
  if not h.ok then return nil end
  local speed = math.sqrt(h.vx * h.vx + h.vy * h.vy + h.vz * h.vz)
  if not h.armed then
    if speed < 0.8 or h.since > 20 then h.armed = true end
    return nil
  end
  if speed < settings.punch_speed then return nil end
  if h.trigger > 0.35 then return nil end                     -- the web hand (web-swing.lua's)
  if settings.fist and h.grip < 0.5 then return nil end
  local nx, ny, nz = h.vx / speed, h.vy / speed, h.vz / speed
  local ex, ey, ez = h.x - head.x, h.y - head.y, h.z - head.z
  local el = math.sqrt(ex * ex + ey * ey + ez * ez)
  if el < 0.05 then return nil end
  local out = (nx * ex + ny * ey + nz * ez) / el               -- moving away from the head
  local kind
  if ny > 0.7 and out > -0.2 then kind = "uppercut"
  elseif ny < -0.7 then kind = "down"
  elseif out > 0.25 or (el > 0.3 and math.abs(ny) < 0.5 and out > -0.3) then kind = "punch"
  else return nil end
  h.armed, h.since = false, 0
  return kind, nx, ny, nz
end

local function do_punch(name, dx, dy, dz)
  local x, y = aim_stick(dx, dy, dz)
  enqueue({"B"}, x, y)
  buzz(name, 0.7, 0.06)
end

local function do_uppercut(name, dx, dy, dz)
  local x, y = aim_stick(dx, dy, dz)
  if settings.uppercut == 0 then
    enqueue({"B"}, x, y) enqueue({"Y"}, x, y) enqueue({"A"}, x, y)
  elseif settings.uppercut == 1 then
    enqueue({"B"}, x, y) enqueue({"A"}, x, y)
  else
    enqueue({"B"}, x, y)
  end
  buzz(name, 0.85, 0.08)
end

local function do_hammer(dx, dy, dz)
  local x, y = aim_stick(head.fx, 0, head.fz)
  enqueue({"Y"}, x, y) enqueue({"B"}, x, y) enqueue({"A"}, x, y)
  buzz("left", 0.9, 0.1) buzz("right", 0.9, 0.1)
end

-- How far a hand is in front of the head, along where the head looks (level).
local function in_front(h) return (h.x - head.x) * head.fx + (h.z - head.z) * head.fz end

local function gestures(state, field)
  local on_ground = state == 1

  -- Grapple: both grips closed within a moment of each other, hands in front and together.
  if settings.grapple then
    for _, name in ipairs(HANDS) do
      local closed = hand[name].grip > 0.75
      if closed and not grapple.was[name] then grapple.edge[name] = field end
      grapple.was[name] = closed
    end
    local l, r = hand.left, hand.right
    if not grapple.active and grapple.was.left and grapple.was.right
       and math.abs(grapple.edge.left - grapple.edge.right) <= 10 and l.ok and r.ok then
      local gx, gy, gz = l.x - r.x, l.y - r.y, l.z - r.z
      if in_front(l) > 0.15 and in_front(r) > 0.15 and gx * gx + gy * gy + gz * gz < 0.5 * 0.5 then
        grapple.active = true
        local x, y = aim_stick(head.fx, 0, head.fz)
        enqueue({"Y", "X"}, x, y, 6, 3)
        buzz("left", 0.6, 0.08) buzz("right", 0.6, 0.08)
        return
      end
    end
    if grapple.active then
      if hand.left.grip < 0.4 or hand.right.grip < 0.4 then
        grapple.active = false
      else
        -- Both fists slammed down while holding him: X (Air Pile Driver in the air).
        if grapple.slam > 0 then grapple.slam = grapple.slam - 1 end
        if grapple.slam == 0 and l.vy < -settings.punch_speed and r.vy < -settings.punch_speed then
          grapple.slam = 30
          enqueue({"X"}, nil, nil)
          buzz("left", 0.9, 0.1) buzz("right", 0.9, 0.1)
        end
        return
      end
    end
  end

  -- Dodges: a quick lean or step sideways, or a duck, on the ground.
  if dodge_cooldown > 0 then dodge_cooldown = dodge_cooldown - 1 end
  if settings.dodge and on_ground and dodge_cooldown == 0 and head.ok then
    local lateral = head.vx * head.rx + head.vz * head.rz
    if math.abs(lateral) > settings.lean_speed then dodge_fields = dodge_fields + 1 else dodge_fields = 0 end
    if dodge_fields >= 2 then
      local s = lateral > 0 and 1 or -1
      local x, y = stick_from_ref(head.rx * s, 0, head.rz * s)
      enqueue({"X"}, x, y)
      dodge_cooldown, dodge_fields = 30, 0
      buzz("left", 0.3, 0.05) buzz("right", 0.3, 0.05)
      return
    elseif head.vy < -1.2 * settings.lean_speed - 0.2 then
      enqueue({"X"}, nil, nil)
      dodge_cooldown = 30
      buzz("left", 0.3, 0.05) buzz("right", 0.3, 0.05)
      return
    end
  end

  -- Punches.
  if not settings.punch then return end
  if pending_down and field - pending_down.field > 10 then
    do_punch(pending_down.hand, pending_down.dx, pending_down.dy, pending_down.dz)
    pending_down = nil
  end
  for _, name in ipairs(HANDS) do
    local kind, dx, dy, dz = punch_kind(name, hand[name], field)
    if kind == "punch" then
      do_punch(name, dx, dy, dz)
    elseif kind == "uppercut" then
      do_uppercut(name, dx, dy, dz)
    elseif kind == "down" then
      if settings.hammer and pending_down and pending_down.hand == OTHER[name] then
        pending_down = nil
        do_hammer(dx, dy, dz)
      elseif settings.hammer then
        pending_down = {hand = name, field = field, dx = dx, dy = dy, dz = dz}
      else
        do_punch(name, dx, dy, dz)
      end
    end
  end
end

-- The right stick as the D-pad in first person (the C-stick, the game's camera, is held centred meanwhile).
local cstick_held = false
local function dpad_from_stick()
  local want = nil
  if settings.dpad and vr.flag("sm2_first_person") then
    local x, y = vr.axis("right", "thumbstick_x") or 0, vr.axis("right", "thumbstick_y") or 0
    if x * x + y * y > 0.7 * 0.7 then
      if math.abs(y) >= math.abs(x) then want = y < 0 and "D-Pad/Down" or "D-Pad/Up"
      else want = x < 0 and "D-Pad/Left" or "D-Pad/Right" end
    end
    if not cstick_held then pad.set_stick(1, "C-Stick", 0, 0) cstick_held = true end
  elseif cstick_held then
    pad.release(1, "C-Stick")
    cstick_held = false
  end
  if want ~= dpad_held then
    if dpad_held then pad.set_button(1, dpad_held, false) end
    if want then pad.set_button(1, want, true) buzz("right", 0.2, 0.03) end
    dpad_held = want
  end
end

local function gameplay_camera()
  local cam_obj = mem.u32(CAM_PTR)
  if not cam_obj or not mem.valid(cam_obj, 0x40) then return nil end
  if mem.u32(cam_obj + 0x10) ~= CHASE1 or mem.u32(cam_obj + 0x14) ~= CHASE2 then return nil end
  if (mem.u8(PAUSE) or 1) ~= 0 or (mem.u8(MAP) or 0) == 0x80 then return nil end
  if mem.u32(HERO + 0x10) ~= HERO_NAME then return nil end
  return mem.u32(cam_obj + 0x30)
end

local active = false
local function stop()
  if not active then return end
  release_everything()
  for _, name in ipairs(DPAD) do pad.set_button(1, name, false) end
  pad.release(1, "C-Stick")
  dpad_held, cstick_held = nil, false
  pending_down = nil
  grapple.active = false
  active = false
end

function on_load() active = true stop() end
function on_unload() active = true stop() end
function on_state_loaded() active = true stop() end
function on_setting_changed() active = true stop() end

function on_frame()
  local field = game.field()
  if last_field then field_dt = math.max(1, math.min(4, field - last_field)) / 60 end
  last_field = field

  local cam_m = (vr.active() and not vr.menu_open()) and gameplay_camera() or nil
  if not cam_m or not (settings.third_person or vr.flag("sm2_first_person"))
     or not read_camera(cam_m) or not update_ref_to_view() or not read_body() then
    stop()
    return
  end
  active = true
  local state = mem.u32(STATE) or 1

  gestures(state, field)
  run_sequencer()
  dpad_from_stick()

  if settings.debug and field % 30 == 0 then
    log(string.format("state %d queue %d step %s grapple %s head lat %.2f", state, #queue,
      step and table.concat(step.buttons, "+") or "-", tostring(grapple.active),
      head.vx * (head.rx or 0) + head.vz * (head.rz or 0)))
  end
end
