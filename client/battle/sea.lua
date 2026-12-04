-- The Limbo's sea, drawn by the game (Sergio, 1 Dec 2026: "il mare non sente la gravità"; preview
-- https://claude.ai/artifact/6wq3fmVr9hDw5WxkhtmEjc). At rest it is as wide as any screen, never cut.
-- When the lever turns the map the sea turns with it, hangs up there, swells and falls in tongues
-- and drops in front of everything (upside down there is no sea, sim/hazards.lua); when the map
-- turns back upright the sea rises from the bottom while the lever cools down, the same line that
-- drowns (sim/hazards.lua river_level).
--
-- Two shader nodes (battle/sea.glsl): over the robots the sea at rest (whoever is in it is under water), in front of everything the
-- falling sea; the drops are particles like the fire's (battle/impact.lua): an ink node under a
-- shaded one (part_goccia, tools/grafica/particelle.py), all the inks before all the colours.
--
--   local s = sea.new()
--   sea.back_nodes(s), sea.front_nodes(s)   -- in drawing order, children of the world
--   sea.flip(s, clock)                      -- the "flip" event
--   sea.update(s, dt, clock, g)             -- every frame
--   local dy = sea.sink(s, g)               -- how far under its level the sea is now (Caronte's boat rides it)
--   sea.spray(s, x, y, vx, vy, n, spread, size)   -- drops of water thrown (Caronte's oar)
--
-- Client only: it reads the match and never changes it.
local sim_hazards = require "sim.hazards"

local M = {}

local rand, sin, sqrt, atan2, min, max, floor = math.random, math.sin, math.sqrt, math.atan2, math.min,
	math.max, math.floor
local DEG = 180 / math.pi

-- the nodes in world units (battle/sea.glsl: X0..X1, Y0..Y1 at rest, Y0..Y2 falling)
local X0, X1, Y0, Y1, Y2 = -3000, 4920, -2400, 400, 3480
-- the map turns in SPIN seconds (battle/hazards.lua), then the sea falls for FALL_END seconds
local SPIN, FALL_END = 0.7, 2.8
-- the fall, in scene units (1280 x 720, y down; the world is 1.5 times): as battle/sea.glsl
local HOLD, G, TOP = 0.35, 1200, 58.67
-- the drops: how many at most, how many a second, their gravity (scene / s^2)
local DROPS, RATE, DROP_G = 180, 260, 2600
-- the sea rising after the turn back, while time is still stopped: from this far under the bottom
local RISE_FROM = -50

local function rgb(r, g, b) return vmath.vector4(r / 255, g / 255, b / 255, 1) end
local INK, WATER = rgb(31, 43, 44), rgb(72, 118, 120)

-- the same smooth noise as battle/sea.glsl
local PH = { { 1.3, 4.4, 2.1 }, { 5.2, 0.7, 3.6 }, { 2.8, 6.0, 0.4 } }
local function noise(x, f, ph)
	return 0.5 + 0.25 * sin(x * f + ph[1]) + 0.15 * sin(x * f * 2.3 + ph[2]) + 0.1 * sin(x * f * 5.1 + ph[3])
end
local function fd(tt, k) return tt > 0 and 0.5 * G * tt * tt * k or 0 end
-- the front (below) and the tail (above) of the falling sheet in column x, t seconds after the turn
local function edges(x, t)
	local n1, n2, n3 = noise(x, 0.0045, PH[1]), noise(x, 0.017, PH[2]), noise(x, 0.011, PH[3])
	local tt = t - HOLD
	return TOP + 30 * n2 * n1 + fd(tt + 0.05 * n1, 0.5 + 1.1 * n2 * n2 + 0.3 * n1),
		-400 + fd(tt - 0.12 - 0.16 * (1 - n3), 0.75 + 0.9 * n3 * n3)
end

local function shader_node(cy, h)
	local n = gui.new_box_node(vmath.vector3((X0 + X1) / 2, cy, 0), vmath.vector3(X1 - X0, h, 0))
	gui.set_adjust_mode(n, gui.ADJUST_FIT)
	gui.set_material(n, "passaggio") -- the sea lives in the transition's material (battle/sea.glsl)
	gui.set_enabled(n, false)
	return n
end

local function drop_node(img, color)
	local n = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(1, 1, 0))
	gui.set_adjust_mode(n, gui.ADJUST_FIT)
	gui.set_texture(n, "battaglia")
	gui.play_flipbook(n, img)
	gui.set_color(n, color)
	gui.set_enabled(n, false)
	return n
end

function M.new()
	local s = { drops = {}, spawn = 0, color = vmath.vector4(0, 0, 0, 1), on_back = false, on_front = false }
	s.back = shader_node((Y0 + Y1) / 2, Y1 - Y0)
	s.front = shader_node((Y0 + Y2) / 2, Y2 - Y0)
	for i = 1, DROPS do
		s.drops[i] = { ink = drop_node("part_goccia_piena", INK), fill = drop_node("part_goccia", WATER) }
	end
	s.next = 1
	return s
end

function M.back_nodes(s)
	return { s.back }
end

function M.front_nodes(s)
	local list = { s.front }
	for _, d in ipairs(s.drops) do list[#list + 1] = d.ink end
	for _, d in ipairs(s.drops) do list[#list + 1] = d.fill end
	return list
end

local function clear(s)
	for _, d in ipairs(s.drops) do
		if d.on then
			d.on = false
			gui.set_enabled(d.ink, false)
			gui.set_enabled(d.fill, false)
		end
	end
end

function M.flip(s, clock)
	s.flip_clock = clock
	s.spawn = 0
	clear(s)
end

-- a drop at (x, y) scene, moving (vx, vy) scene / s, of radius r scene; g: its gravity (scene /
-- s², DROP_G if nil); life: seconds before it shrinks away (nil: until it leaves the screen)
local function drop(s, x, y, vx, vy, r, g, life)
	local d = s.drops[s.next]
	s.next = s.next % DROPS + 1
	d.on, d.x, d.y, d.vx, d.vy, d.r = true, x, y, vx, vy, r
	d.g, d.r0, d.life, d.life0 = g or DROP_G, r, life, life
	gui.set_enabled(d.ink, true)
	gui.set_enabled(d.fill, true)
end

-- the drop's node: the head (round, right in the image: 20 of 44 high, its middle 16 of 76 right
-- of the image's middle) on the drop, the tail behind it longer the faster it goes
local SIZE, POS, EULER = vmath.vector3(0, 0, 1), vmath.vector3(0, 0, 0), vmath.vector3(0, 0, 0)
local function place(n, d, grow, ux, uy, ang)
	local r = (d.r + grow) * 1.5
	local sp = sqrt(d.vx * d.vx + d.vy * d.vy)
	local q = (1 + 1.6 * (1.2 + min(2.2, sp / 900))) / 3.6
	local h = r * 2.2
	local w = h * 76 / 44 * q
	SIZE.x, SIZE.y = w, h
	gui.set_size(n, SIZE)
	local back = w * 16 / 76
	POS.x, POS.y = d.x * 1.5 - ux * back, 1080 - d.y * 1.5 - uy * back
	gui.set_position(n, POS)
	EULER.z = ang
	gui.set_euler(n, EULER)
end

local function step_drops(s, dt)
	for _, d in ipairs(s.drops) do
		if d.on then
			d.vy = d.vy + d.g * dt
			d.x, d.y = d.x + d.vx * dt, d.y + d.vy * dt
			if d.life then
				d.life = d.life - dt
				d.r = d.r0 * max(0, d.life / d.life0)
			end
			if d.y > 1300 or (d.life and d.life <= 0) then
				d.on = false
				gui.set_enabled(d.ink, false)
				gui.set_enabled(d.fill, false)
			else
				-- the world is y up: the direction flips its y
				local sp = sqrt(d.vx * d.vx + d.vy * d.vy)
				local ux, uy = d.vx / sp, -d.vy / sp
				local ang = atan2(uy, ux) * DEG
				place(d.ink, d, 1.2, ux, uy, ang)
				place(d.fill, d, 0, ux, uy, ang)
			end
		end
	end
end

local function set(s, node, b, clock)
	local t = clock % 16
	local whole = floor(t)
	s.color.x, s.color.y, s.color.z, s.color.w = t - whole, whole / 255, b, 1
	gui.set_color(node, s.color)
end

local function show(s, back, front)
	if back ~= s.on_back then s.on_back = back; gui.set_enabled(s.back, back) end
	if front ~= s.on_front then s.on_front = front; gui.set_enabled(s.front, front) end
end

function M.update(s, dt, clock, g)
	local hz = g and g.river and g.hz
	s.level = nil
	if not hz or hz.flip == nil then
		show(s, false, false)
		return
	end
	local t = s.flip_clock and clock - s.flip_clock
	if hz.flip == 1 then
		-- upside down: the sea hangs while the map turns, then falls away
		local tf = t and t - SPIN
		if tf and tf < FALL_END then
			show(s, false, true)
			set(s, s.front, 0.5 + (min(tf, 3) + 1) / 8, clock)
			-- the drops: from the falling fronts, where the sheet is still there
			if tf > HOLD + 0.05 then
				s.spawn = s.spawn + dt * RATE
				while s.spawn >= 1 do
					s.spawn = s.spawn - 1
					local x = -300 + rand() * 1880
					local lead, tail = edges(x, tf)
					if lead - tail > 3 and lead < 760 then
						drop(s, x + (rand() - 0.5) * 6, lead - 3, (rand() - 0.5) * 180,
							G * (tf - HOLD) * (0.7 + rand() * 0.6), 3 + rand() * 9)
					end
				end
			end
		else
			show(s, false, false)
		end
	else
		-- upright: all of it, or rising from the bottom after the turn back
		local level = g.river
		if hz.n > 0 and t then
			if t < SPIN then
				level = nil
			elseif hz.freeze > 0 then
				local k = min(1, (t - SPIN) / (1.5 - SPIN))
				level = RISE_FROM * (1 - k * (2 - k))
			else
				level = sim_hazards.river_level(g, hz)
			end
			-- a splash now and then where the rising sea breaks
			if level and level < g.river and rand() < dt * 40 then
				drop(s, -160 + rand() * 1600, 720 - level / 1.5 - 2, (rand() - 0.5) * 80, -260 - rand() * 200,
					2 + rand() * 2.5)
			end
		end
		show(s, level ~= nil, false)
		s.level = level or RISE_FROM
		if level then set(s, s.back, 0.05 + (max(-100, level) + 100) / 1000, clock) end
	end
	step_drops(s, dt)
end

-- n drops of water at (x, y) world, thrown along (vx, vy) world / s, spread wide (Caronte's oar
-- splashes, sim/ferry.lua: battle/ferry.lua, game.gui_script); g: their gravity in world / s²
-- (nil: a drop's own, falling fast), life: seconds before they shrink away
function M.spray(s, x, y, vx, vy, n, spread, size, g, life)
	size = size or 1
	for _ = 1, n do
		drop(s, x / 1.5 + (rand() - 0.5) * 6, 720 - y / 1.5 + (rand() - 0.5) * 6,
			(vx + (rand() - 0.5) * spread) / 1.5, -(vy + (rand() - 0.5) * spread) / 1.5, (2 + rand() * 4) * size,
			g and g / 1.5, life)
	end
end

function M.sink(s, g)
	return s.level and g.river and max(0, g.river - s.level) or 0
end

return M
